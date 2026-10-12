import { createBrowserRouter } from 'react-router-dom';
import RootLayout from './shared/components/RootLayout';
import LandingPage from './features/landing/pages/LandingPage';
import ProjectPage from './features/project/pages/ProjectPage';
import ContributorsPage from './features/contributors/pages/ContributorsPage';
import ScreensGalleryPage from './features/project/pages/ScreensGalleryPage';
import PrivacyPolicyPage from './features/legal/pages/PrivacyPolicyPage';
import TermsConditionsPage from './features/legal/pages/TermsConditionsPage';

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
        path: '*',
        element: <LandingPage />,
      },
    ],
  },
]);

export default router;
