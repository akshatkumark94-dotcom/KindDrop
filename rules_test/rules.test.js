import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails, assertSucceeds, initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Bytes, addDoc, collection, doc, getDoc, getDocs, query, setDoc, updateDoc, where,
} from 'firebase/firestore';

let env;
const as = (uid) => env.authenticatedContext(uid).firestore();
const photo = (size, donorId = 'donor') => ({
  donorId, bytes: Bytes.fromUint8Array(new Uint8Array(size)),
});

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-kinddrop',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});
after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(doc(db, 'ngo_accounts/ngo'), { approved: true });
    await setDoc(doc(db, 'users/donor'), { name: 'Asha', role: 'donor' });
    await setDoc(doc(db, 'donations/d1'), { donorId: 'donor', status: 'pending', foodType: 'Rice' });
  });
});

test('logged-out visitors cannot read anything', async () => {
  const db = env.unauthenticatedContext().firestore();
  await assertFails(getDoc(doc(db, 'donations/d1')));
  await assertFails(getDoc(doc(db, 'users/donor')));
});

test('a donor can create a donation and alert NGOs', async () => {
  const donation = await assertSucceeds(
    addDoc(collection(as('donor'), 'donations'), { donorId: 'donor', status: 'pending' }),
  );
  await assertSucceeds(addDoc(collection(as('donor'), 'notifications'), {
    type: 'new_donation', recipientRole: 'ngo', donationId: donation.id, isRead: false,
  }));
});

test('a donor can save a photo for their own donation', async () => {
  await assertSucceeds(setDoc(doc(as('donor'), 'donation_photos/d1'), photo(200000)));
});

test('the largest photo the app sends is accepted', async () => {
  await assertSucceeds(setDoc(doc(as('donor'), 'donation_photos/d1'), photo(700000)));
});

test('oversized photos and photos for other donations are refused', async () => {
  await assertFails(setDoc(doc(as('donor'), 'donation_photos/d1'), photo(700001)));
  await assertFails(setDoc(doc(as('other'), 'donation_photos/d1'), photo(100, 'other')));
});

test('only the donor and NGOs can see a photo', async () => {
  await setDoc(doc(as('donor'), 'donation_photos/d1'), photo(100));
  await assertSucceeds(getDoc(doc(as('ngo'), 'donation_photos/d1')));
  await assertSucceeds(getDoc(doc(as('donor'), 'donation_photos/d1')));
  await assertFails(getDoc(doc(as('other'), 'donation_photos/d1')));
});

test('donors see only their own donations', async () => {
  const donations = (uid) => collection(as(uid), 'donations');
  await assertSucceeds(getDocs(query(donations('donor'), where('donorId', '==', 'donor'))));
  await assertFails(getDocs(donations('donor')));
  await assertFails(getDoc(doc(as('other'), 'donations/d1')));
  await assertSucceeds(getDocs(query(donations('ngo'), where('status', '==', 'pending'))));
});

test('an NGO can accept, collect and deliver', async () => {
  const donation = doc(as('ngo'), 'donations/d1');
  await assertSucceeds(updateDoc(donation, {
    status: 'accepted', ngoId: 'ngo', ngoName: 'Hope', acceptedAt: new Date(),
  }));
  await assertSucceeds(updateDoc(donation, { status: 'picking_up' }));
  await assertSucceeds(updateDoc(donation, { status: 'delivered', deliveredAt: new Date() }));
});

test('donors cannot approve themselves or accept donations', async () => {
  await assertFails(setDoc(doc(as('donor'), 'ngo_accounts/donor'), { approved: true }));
  await assertFails(updateDoc(doc(as('donor'), 'donations/d1'), { status: 'accepted' }));
});
