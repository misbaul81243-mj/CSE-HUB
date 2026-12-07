import { createApp } from './app.js';
import { env } from './config/env.js';
import {
  getFirebaseAuthStrategy,
  isFirebaseAuthEnabled,
} from './config/firebase.js';
import { datastore } from './data/datastore.js';

const app = createApp();

app.listen(env.port, () => {
  console.log('====================================================');
  console.log(`  CSE HUB Backend API running on http://localhost:${env.port}`);
  console.log(`  Android Emulator URL: http://10.0.2.2:${env.port}`);
  console.log(`  Database Mode:    ${datastore.getDatabaseMode()}`);
  console.log(
    `  Firebase Auth:    ${
      isFirebaseAuthEnabled()
        ? `ENABLED (${getFirebaseAuthStrategy()})`
        : 'DEV FALLBACK (local JWT)'
    }`
  );
  console.log(`  Firebase Project: ${env.firebaseProjectId || 'not-set'}`);
  console.log('====================================================');
});
