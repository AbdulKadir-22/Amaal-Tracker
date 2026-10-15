import '../../domain/models/ibadah_progress.dart';

/// Data Transfer Object representing [IbadahProgress].
class IbadahProgressModel {
  final IbadahType type;
  final int completed;
  final int target;
  final IbadahUnit unit;

  const IbadahProgressModel({
    required this.type,
    required this.completed,
    required this.target,
    required this.unit,
  });

  /// Converts this DTO to the pure domain [IbadahProgress] entity.
  IbadahProgress toDomain() {
    return IbadahProgress(
      type: type,
      completed: completed,
      target: target,
      unit: unit,
    );
  }

  /// Creates a DTO from a pure domain [IbadahProgress] entity.
  factory IbadahProgressModel.fromDomain(IbadahProgress progress) {
    return IbadahProgressModel(
      type: progress.type,
      completed: progress.completed,
      target: progress.target,
      unit: progress.unit,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IbadahProgressModel &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          completed == other.completed &&
          target == other.target &&
          unit == other.unit;

  @override
  int get hashCode =>
      type.hashCode ^ completed.hashCode ^ target.hashCode ^ unit.hashCode;
}
