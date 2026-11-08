import 'dart:async';
import 'package:flutter/foundation.dart';
import '../network/api_client.dart';
import '../network/connectivity_service.dart';
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/models/user_model.dart';
import 'pending_sync_item.dart';

class SyncService {
  final ApiClient _apiClient;
  final AuthLocalDataSource _localDataSource;
  final ConnectivityService _connectivityService;

  final StreamController<int> _pendingCountController =
      StreamController<int>.broadcast();
  final StreamController<bool> _isSyncingController =
      StreamController<bool>.broadcast();

  StreamSubscription? _connectivitySub;
  bool _isSyncing = false;

  SyncService({
    required ApiClient apiClient,
    required AuthLocalDataSource localDataSource,
    required ConnectivityService connectivityService,
  })  : _apiClient = apiClient,
        _localDataSource = localDataSource,
        _connectivityService = connectivityService {
    _init();
  }

  Stream<int> get onPendingCountChanged => _pendingCountController.stream;
  Stream<bool> get onIsSyncingChanged => _isSyncingController.stream;
  bool get isSyncing => _isSyncing;

  bool get _isGuest =>
      _localDataSource.getUser() == null &&
      _localDataSource.getGuestProfile() != null;

  int get pendingCount => _isGuest ? 0 : _localDataSource.getPendingSyncQueue().length;

  void _init() {
    _connectivitySub = _connectivityService.onConnectivityChanged.listen((isOnline) {
      if (isOnline && !_isGuest) {
        debugPrint('Network connection restored. Auto-triggering pending sync queue...');
        processQueue();
      }
    });

    // Notify initial pending count
    _notifyCountChanged();
  }

  Future<PendingSyncItem?> enqueueAction({
    required String actionType,
    required String endpoint,
    required String method,
    required Map<String, dynamic> payload,
  }) async {
    if (_isGuest) {
      debugPrint('SyncService: Skipping enqueueAction for guest mode.');
      return null;
    }

    // Coalesce updates of the same actionType (e.g. UPDATE_PROFILE) so latest values win
    final existingQueue = _localDataSource.getPendingSyncQueue();
    for (final existing in existingQueue) {
      if (existing.actionType == actionType && existing.endpoint == endpoint) {
        await _localDataSource.removePendingSyncItem(existing.id);
      }
    }

    final item = PendingSyncItem(
      id: 'sync_${DateTime.now().millisecondsSinceEpoch}_${payload.hashCode}',
      actionType: actionType,
      endpoint: endpoint,
      method: method,
      payload: payload,
      createdAt: DateTime.now(),
    );

    await _localDataSource.savePendingSyncItem(item);
    _notifyCountChanged();
    debugPrint('Queued offline action [${item.actionType}] for endpoint: ${item.endpoint}');

    // If online right now, attempt immediate sync
    if (_connectivityService.isOnline) {
      unawaited(processQueue());
    }

    return item;
  }

  Future<void> processQueue() async {
    if (_isSyncing) return;
    if (_isGuest) return;
    if (!_connectivityService.isOnline) return;

    final queue = _localDataSource.getPendingSyncQueue();
    if (queue.isEmpty) return;

    _isSyncing = true;
    _isSyncingController.add(true);
    debugPrint('Starting background sync processing of ${queue.length} item(s)...');

    // Ensure access token is valid before starting sync batch
    await _apiClient.attemptTokenRefresh();

    for (final item in queue) {
      if (!_connectivityService.isOnline) {
        debugPrint('Connectivity lost during sync execution. Halting processing.');
        break;
      }

      try {
        debugPrint('Syncing action [${item.actionType}] -> ${item.method} ${item.endpoint}');
        dynamic response;

        switch (item.method.toUpperCase()) {
          case 'POST':
            response = await _apiClient.post(
              item.endpoint,
              body: item.payload,
              requireAuth: true,
            );
            break;
          case 'PATCH':
            response = await _apiClient.patch(
              item.endpoint,
              body: item.payload,
              requireAuth: true,
            );
            break;
          case 'PUT':
            response = await _apiClient.put(
              item.endpoint,
              body: item.payload,
              requireAuth: true,
            );
            break;
          case 'DELETE':
            response = await _apiClient.delete(
              item.endpoint,
              requireAuth: true,
            );
            break;
          default:
            response = await _apiClient.post(
              item.endpoint,
              body: item.payload,
              requireAuth: true,
            );
        }

        // If sync updated user profile, save updated user profile locally
        if (response is Map<String, dynamic>) {
          try {
            final updatedUser = UserModel.fromJson(response);
            if (updatedUser.id.isNotEmpty) {
              await _localDataSource.saveUser(updatedUser);
            }
          } catch (_) {
            // Ignore non-user json response
          }
        }

        // Successfully synced -> remove from queue box
        await _localDataSource.removePendingSyncItem(item.id);
        _notifyCountChanged();
        debugPrint('Successfully synced item [${item.id}].');
      } on NetworkException {
        debugPrint('Network error while processing item [${item.id}]. Will retry on next reconnection.');
        break;
      } on AuthRejectedException {
        debugPrint('Authentication definitively rejected during sync processing. Halting.');
        break;
      } on UnauthenticatedException {
        debugPrint('Authentication temporarily unverified during sync processing. Will retry later.');
        break;
      } catch (e) {
        debugPrint('Failed to sync item [${item.id}]: $e. Removing bad payload from queue.');
        await _localDataSource.removePendingSyncItem(item.id);
        _notifyCountChanged();
      }
    }

    _isSyncing = false;
    _isSyncingController.add(false);
  }

  void _notifyCountChanged() {
    if (!_pendingCountController.isClosed) {
      _pendingCountController.add(pendingCount);
    }
  }

  void dispose() {
    _connectivitySub?.cancel();
    _pendingCountController.close();
    _isSyncingController.close();
  }
}
