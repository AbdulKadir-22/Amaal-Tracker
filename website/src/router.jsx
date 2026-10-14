/* eslint-disable react-refresh/only-export-components */
import { lazy } from 'react';
import { createBrowserRouter } from 'react-router-dom';
import RootLayout from './shared/components/RootLayout';
import LandingPage from './features/landing/pages/LandingPage';

const ProjectPage = lazy(() => import('./features/project/pages/ProjectPage'));
const ContributorsPage = lazy(() => import('./features/contributors/pages/ContributorsPage'));
const PrivacyPage = lazy(() => import('./features/legal/pages/PrivacyPage'));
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
        element: <PrivacyPage />,
      },
      {
        path: '*',
        element: <NotFoundPage />,
      },
    ],
  },
]);

export default router;
