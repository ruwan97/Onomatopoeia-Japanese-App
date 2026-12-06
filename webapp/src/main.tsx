import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { createBrowserRouter, createMemoryRouter, RouterProvider } from 'react-router-dom';
import Layout from '@/components/Layout';
import Home from '@/pages/Home';
import NotFound from '@/pages/NotFound';
import './index.css';
import { setupPWA } from '@/pwa';
import { restoreSession } from '@/lib/account';

import Explore from '@/pages/Explore';
import { CategoriesPage, CategoryDetailPage } from '@/pages/Categories';
import WordDetail from '@/pages/WordDetail';
import Flashcards from '@/pages/Flashcards';
import QuizMenu from '@/pages/QuizMenu';
import QuizPlay from '@/pages/QuizPlay';
import Library from '@/pages/Library';
import Profile from '@/pages/Profile';
import Privacy from '@/pages/Privacy';

const s = (el: React.ReactNode) => el;

// VITE_DEMO builds a single self-contained HTML file (used for the hosted demo), which can't use URL paths.
const createRouter = import.meta.env.VITE_DEMO ? createMemoryRouter : createBrowserRouter;
const router = createRouter([
  {
    element: <Layout />,
    children: [
      { index: true, element: <Home /> },
      { path: 'explore', element: s(<Explore />) },
      { path: 'categories', element: s(<CategoriesPage />) },
      { path: 'categories/:slug', element: s(<CategoryDetailPage />) },
      { path: 'word/:id', element: s(<WordDetail />) },
      { path: 'flashcards', element: s(<Flashcards />) },
      { path: 'quiz', element: s(<QuizMenu />) },
      { path: 'quiz/play', element: s(<QuizPlay />) },
      { path: 'library', element: s(<Library />) },
      { path: 'profile', element: s(<Profile />) },
      { path: 'privacy', element: s(<Privacy />) },
      { path: '*', element: <NotFound /> },
    ],
  },
]);

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <RouterProvider router={router} />
  </StrictMode>,
);

setupPWA();
restoreSession();
