import { createBrowserRouter } from 'react-router-dom';
import RootLayout from './shared/components/RootLayout';
import LandingPage from './features/landing/pages/LandingPage';
import ProjectPage from './features/project/pages/ProjectPage';
import ContributorsPage from './features/contributors/pages/ContributorsPage';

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
        path: '/contributors',
        element: <ContributorsPage />,
      },
      {
        path: '/sponsorship',
        element: <ContributorsPage />,
      },
      {
        path: '*',
        element: <LandingPage />,
      },
    ],
  },
]);

export default router;
