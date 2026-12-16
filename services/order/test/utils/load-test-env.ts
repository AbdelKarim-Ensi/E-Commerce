// AJOUT : environnement de test autonome pour le service order
import { generateKeyPairSync } from 'crypto';
import * as dotenv from 'dotenv';
import { mkdtempSync, writeFileSync } from 'fs';
import { tmpdir } from 'os';
import * as path from 'path';

process.env.NODE_ENV = 'test';
dotenv.config({ path: path.resolve(__dirname, '../../.env.test') });

process.env.DATABASE_URL ??=
  'postgresql://ecommerce_user:postgres_test@localhost:5432/order_test_db';
process.env.REDIS_HOST ??= 'localhost';
process.env.REDIS_PORT ??= '6379';
process.env.STRIPE_SECRET_KEY ??= 'sk_test_fake_key';
process.env.STRIPE_WEBHOOK_SECRET ??= 'whsec_fake_secret';

// Paire RSA jetable : identity signe les tokens en prod, ici c'est le test.
const dir = mkdtempSync(path.join(tmpdir(), 'order-jwt-'));
const { publicKey, privateKey } = generateKeyPairSync('rsa', {
  modulusLength: 2048,
  publicKeyEncoding: { type: 'spki', format: 'pem' },
  privateKeyEncoding: { type: 'pkcs8', format: 'pem' },
});
process.env.JWT_PUBLIC_KEY_PATH = path.join(dir, 'public.pem');
process.env.JWT_PRIVATE_KEY_PATH = path.join(dir, 'private.pem');
writeFileSync(process.env.JWT_PUBLIC_KEY_PATH, publicKey);
writeFileSync(process.env.JWT_PRIVATE_KEY_PATH, privateKey);
