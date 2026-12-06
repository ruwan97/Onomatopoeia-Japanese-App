import { StrictMode, Suspense, lazy } from 'react';
import { createRoot } from 'react-dom/client';
import { createBrowserRouter, RouterProvider } from 'react-router-dom';
import Layout from '@/components/Layout';
import Home from '@/pages/Home';
import NotFound from '@/pages/NotFound';
import './index.css';

// Code-split everything except the landing page.
const Explore = lazy(() => import('@/pages/Explore'));
const CategoriesPage = lazy(() => import('@/pages/Categories').then((m) => ({ default: m.CategoriesPage })));
const CategoryDetailPage = lazy(() => import('@/pages/Categories').then((m) => ({ default: m.CategoryDetailPage })));
const WordDetail = lazy(() => import('@/pages/WordDetail'));
const Flashcards = lazy(() => import('@/pages/Flashcards'));
const QuizMenu = lazy(() => import('@/pages/QuizMenu'));
const QuizPlay = lazy(() => import('@/pages/QuizPlay'));
const Library = lazy(() => import('@/pages/Library'));
const Profile = lazy(() => import('@/pages/Profile'));

const Loading = () => (
  <div className="flex justify-center py-24" aria-label="Loading">
    <span className="size-8 animate-spin rounded-full border-4 border-brand-200 border-t-brand-600" />
  </div>
);

const s = (el: React.ReactNode) => <Suspense fallback={<Loading />}>{el}</Suspense>;

const router = createBrowserRouter([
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
      { path: '*', element: <NotFound /> },
    ],
  },
]);

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <RouterProvider router={router} />
  </StrictMode>,
);
