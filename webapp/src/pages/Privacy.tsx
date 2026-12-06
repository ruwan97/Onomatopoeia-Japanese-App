import { Link } from 'react-router-dom';
import { usePageTitle } from '@/components/ui';

const CONTACT = 'ruwanchamikara1997@gmail.com';
const UPDATED = '7 December 2026';

export default function Privacy() {
  usePageTitle('Privacy policy');
  return (
    <article className="card mx-auto max-w-3xl p-6 leading-relaxed sm:p-10 [&_h2]:mt-8 [&_h2]:text-lg [&_h2]:font-extrabold [&_li]:mt-1.5 [&_p]:mt-3 [&_ul]:mt-3 [&_ul]:list-disc [&_ul]:pl-5">
      <h1 className="page-title">Privacy policy</h1>
      <p className="text-sm text-muted">Last updated: {UPDATED}</p>

      <p>
        Japanese Onomatopoeia (<strong>japanese-onomatopoeia.web.app</strong>) is a free app for learning Japanese sound and
        feeling words. This page explains what information the app uses and why.
      </p>

      <h2>Using the app without signing in</h2>
      <p>
        You can use every feature without an account. Your progress (XP, streak, favorites, learned words, quiz results and
        settings) is saved only in your own browser on your device. It is not sent to us.
      </p>

      <h2>Signing in with Google</h2>
      <p>Signing in is optional. If you sign in with your Google account, the app receives from Google:</p>
      <ul>
        <li>your name, email address and profile photo, and</li>
        <li>a user ID that identifies your account.</li>
      </ul>
      <p>
        The app uses these only to show your name and photo in the app and to save your learning progress to your account,
        so you can continue on another phone or computer. It does not access your Gmail, contacts, files or anything else in
        your Google account.
      </p>

      <h2>What is stored and where</h2>
      <p>
        For signed-in students, the app stores your learning progress (the same items listed above) together with your user
        ID. It is stored with Google Firebase (Firebase Authentication and Cloud Firestore). Security rules allow only you to
        read or change your own progress.
      </p>

      <h2>What we don’t do</h2>
      <ul>
        <li>No ads, and no advertising or tracking cookies.</li>
        <li>Your information is never sold or shared with anyone else.</li>
        <li>Your email address is not used to send you messages.</li>
      </ul>

      <h2>Deleting your data</h2>
      <ul>
        <li>
          Signed in: open <Link to="/profile" className="font-bold text-brand-600 hover:underline dark:text-brand-300">Profile</Link> and
          choose <strong>Delete my saved data</strong>. This removes your progress from our database and signs you out.
        </li>
        <li>Not signed in: use <strong>Reset progress</strong> in Profile, or clear your browser’s site data.</li>
        <li>
          You can also ask us to delete your data by email at <a className="font-bold text-brand-600 hover:underline dark:text-brand-300" href={`mailto:${CONTACT}`}>{CONTACT}</a>.
        </li>
      </ul>

      <h2>Children</h2>
      <p>
        The app is made for students. Signing in requires a Google account, which follows Google’s own age rules. Younger
        students can use the app without signing in.
      </p>

      <h2>Changes</h2>
      <p>If this policy changes, the updated version will be posted on this page with a new date.</p>

      <h2>Contact</h2>
      <p>
        Questions about privacy: <a className="font-bold text-brand-600 hover:underline dark:text-brand-300" href={`mailto:${CONTACT}`}>{CONTACT}</a>
      </p>
    </article>
  );
}
