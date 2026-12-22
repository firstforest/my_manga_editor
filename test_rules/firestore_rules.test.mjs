// firestore.rules のテスト。Firestore エミュレータに対して流す (`mise run test-rules`)。

import { readFile } from 'node:fs/promises';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  collectionGroup,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  setDoc,
  updateDoc,
} from 'firebase/firestore';

const OWNER = 'owner';
const OTHER = 'other';

// ユーザー配下でアプリが使う全階層
const USER_DOCS = [
  `users/${OWNER}`,
  `users/${OWNER}/mangas/m1`,
  `users/${OWNER}/mangas/m1/pages/p1`,
  `users/${OWNER}/mangas/m1/deltas/d1`,
];

let env;

before(async () => {
  env = await initializeTestEnvironment({
    // demo- で始まるプロジェクト ID は、エミュレータが実在のプロジェクトに接続しない
    projectId: 'demo-my-manga-editor',
    firestore: {
      rules: await readFile(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    for (const path of [...USER_DOCS, 'config/app', 'config/other', 'unknown/doc']) {
      await setDoc(doc(db, path), { name: 'seed' });
    }
  });
});

after(() => env?.cleanup());

const asUser = (uid) => env.authenticatedContext(uid).firestore();
const asGuest = () => env.unauthenticatedContext().firestore();

async function assertNoAccess(db, path) {
  await assertFails(getDoc(doc(db, path)));
  await assertFails(setDoc(doc(db, path), { name: 'x' }));
  await assertFails(updateDoc(doc(db, path), { name: 'x' }));
  await assertFails(deleteDoc(doc(db, path)));
  await assertFails(setDoc(doc(db, `${path}-new`), { name: 'x' }));
}

describe('users/{userId} 配下', () => {
  for (const path of USER_DOCS) {
    test(`本人は読み書きできる: ${path}`, async () => {
      const db = asUser(OWNER);
      await assertSucceeds(getDoc(doc(db, path)));
      await assertSucceeds(updateDoc(doc(db, path), { name: 'x' }));
      await assertSucceeds(deleteDoc(doc(db, path)));
      await assertSucceeds(setDoc(doc(db, path), { name: 'x' }));
    });

    test(`他人は読み書きできない: ${path}`, () => assertNoAccess(asUser(OTHER), path));

    test(`未ログインでは読み書きできない: ${path}`, () => assertNoAccess(asGuest(), path));
  }

  for (const path of [
    `users/${OWNER}/mangas`,
    `users/${OWNER}/mangas/m1/pages`,
    `users/${OWNER}/mangas/m1/deltas`,
  ]) {
    test(`一覧は本人だけが取れる: ${path}`, async () => {
      await assertSucceeds(getDocs(collection(asUser(OWNER), path)));
      await assertFails(getDocs(collection(asUser(OTHER), path)));
      await assertFails(getDocs(collection(asGuest(), path)));
    });
  }

  for (const name of ['mangas', 'pages', 'deltas']) {
    test(`全ユーザーを横断する検索はできない: ${name}`, async () => {
      await assertFails(getDocs(collectionGroup(asUser(OTHER), name)));
      await assertFails(getDocs(collectionGroup(asGuest(), name)));
    });
  }

  test('ユーザーの一覧は取れない', async () => {
    await assertFails(getDocs(collection(asUser(OTHER), 'users')));
    await assertFails(getDocs(collection(asGuest(), 'users')));
  });
});

describe('config/app', () => {
  test('未ログインでも読める', () => assertSucceeds(getDoc(doc(asGuest(), 'config/app'))));

  test('ログインしていても書けない', async () => {
    const ref = doc(asUser(OWNER), 'config/app');
    await assertFails(setDoc(ref, { minSupportedBuildNumber: 999 }));
    await assertFails(updateDoc(ref, { minSupportedBuildNumber: 999 }));
    await assertFails(deleteDoc(ref));
  });
});

describe('ルールに書いていないパス', () => {
  for (const path of ['config/other', 'unknown/doc']) {
    test(`読み書きできない: ${path}`, () => assertNoAccess(asUser(OWNER), path));
  }
});
