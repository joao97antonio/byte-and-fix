import { bootstrap } from './app/bootstrap';
import './presentation/styles/global.css';

const root = document.querySelector<HTMLDivElement>('#app');

if (!root) {
  throw new Error('Application root element #app was not found.');
}

bootstrap(root);
