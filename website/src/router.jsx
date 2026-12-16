/* eslint-disable react-refresh/only-export-components */
import { lazy } from 'react';
import { createBrowserRouter } from 'react-router-dom';
import RootLayout from './shared/components/RootLayout';
import LandingPage from './features/landing/pages/LandingPage';

const ProjectPage = lazy(() => import('./features/project/pages/ProjectPage'));
const ContributorsPage = lazy(() => import('./features/contributors/pages/ContributorsPage'));
const ScreensGalleryPage = lazy(() => import('./features/project/pages/ScreensGalleryPage'));
const PrivacyPolicyPage = lazy(() => import('./features/legal/pages/PrivacyPolicyPage'));
const TermsConditionsPage = lazy(() => import('./features/legal/pages/TermsConditionsPage'));
const DeleteAccountPage = lazy(() => import('./features/legal/pages/DeleteAccountPage'));
const NotFoundPage = lazy(() => import('./shared/pages/NotFoundPage'));

export const router = createBrowserRouter([

  {
    element: <RootLayout />,
    children: [
      {
        path: '/',
        element: <LandingPage />,
      },
      {
        path: '/project',
        element: <ProjectPage />,
      },
      {
        path: '/screens',
        element: <ScreensGalleryPage />,
      },
      {
        path: '/project/screens',
        element: <ScreensGalleryPage />,
      },
      {
        path: '/contributors',
        element: <ContributorsPage />,
      },
      {
        path: '/sponsorship',
        element: <ContributorsPage />,
      },
      {
        path: '/privacy',
        element: <PrivacyPolicyPage />,
      },
      {
        path: '/terms',
        element: <TermsConditionsPage />,
      },
      {
        path: '/delete-account',
        element: <DeleteAccountPage />,
      },
      {
        path: '*',
        element: <NotFoundPage />,
      },
    ],
  },
]);

export default router;
