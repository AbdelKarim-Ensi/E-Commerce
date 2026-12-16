#!/usr/bin/env bash
# Extraction du service identity (auth + users). À lancer depuis la racine du repo,
# sur la branche feat/identity. Le monolithe (backend/) est seulement lu, jamais modifié.
# Pas de node requis sur l'hôte : JSON via python3, lockfile et vérification via docker.
set -eu

[ -d backend/src/modules/auth ] && [ -f docker-compose.yml ] || { echo "Lance-moi à la racine du repo"; exit 1; }
[ -d services/catalog ] || { echo "services/catalog absent : branche feat/identity pas issue de feat/catalog ?"; exit 1; }
[ ! -e services/identity/package.json ] || { echo "services/identity existe déjà, je ne l'écrase pas"; exit 1; }

git diff --quiet -- docker-compose.yml nginx/nginx.conf || { echo "docker-compose.yml/nginx.conf déjà modifiés : git checkout -- docker-compose.yml nginx/nginx.conf d'abord"; exit 1; }
S=services/identity
C=services/catalog
mkdir -p $S/src/{modules,config,health} $S/prisma

# 1. Code copié tel quel (mêmes chemins relatifs, donc mêmes imports)
cp -r backend/src/modules/{auth,users} $S/src/modules/
cp -r backend/src/{prisma,firebase} $S/src/
cp backend/src/config/{rate-limit.module,custom-throttler.guard,env.validation}.ts $S/src/config/
cp backend/prisma/schema.prisma $S/prisma/
find $S/src \( -name '*.spec.ts' -o -name 'prisma.mock.ts' \) -delete   # tests repris plus tard

# 2. Squelette repris de catalog (Dockerfile, tsconfig, nest-cli, health, main, app.module...)
for f in Dockerfile .dockerignore package.json tsconfig.json tsconfig.build.json nest-cli.json; do
  [ -f $C/$f ] && cp $C/$f $S/$f
done
[ -d $C/src/health ] && cp -r $C/src/health/. $S/src/health/
cp $C/src/main.ts $S/src/main.ts
cp $C/src/app.module.ts $S/src/app.module.ts
grep -rl "catalog" $S --include=Dockerfile --include='*.ts' --include='*.json' 2>/dev/null \
  | xargs -r sed -i 's/catalog/identity/g; s/3001/3002/g'

# 3. env.validation : on retire ce qu'identity n'utilise pas (SMTP, Supabase)
sed -i -E '/^\s*(SMTP_[A-Z]+|SUPABASE_[A-Z_]+):/d' $S/src/config/env.validation.ts

# 4. Producteur de mails minimal : pas de processors (le service notification les consomme déjà)
mkdir -p $S/src/modules/notifications/queues
cp backend/src/modules/notifications/queues/notifications.queue.ts $S/src/modules/notifications/queues/
cat > $S/src/modules/notifications/notifications.module.ts <<'EOF'
import { Global, Module } from '@nestjs/common';
import { BullModule } from '@nestjs/bullmq';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { NotificationsQueue } from './queues/notifications.queue';

// Producteur seulement : aucun processor ici, sinon double traitement.
@Global()
@Module({
  imports: [
    BullModule.forRootAsync({
      imports: [ConfigModule],
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        connection: {
          host: config.get<string>('REDIS_HOST'),
          port: config.get<number>('REDIS_PORT'),
          password: config.get<string>('REDIS_PASSWORD') || undefined,
        },
      }),
    }),
    BullModule.registerQueue(
      { name: 'invoices' },
      { name: 'emails' },
      { name: 'password-reset' },
      { name: 'email-verification' },
      { name: 'order-cancelled' },
      { name: 'newsletter' },
    ),
  ],
  providers: [NotificationsQueue],
  exports: [NotificationsQueue],
})
export class NotificationsModule {}
EOF

# 5. app.module : on remplace les modules métier de catalog par ceux d'identity
python3 - <<'PY'
import re, pathlib
p = pathlib.Path('services/identity/src/app.module.ts')
t = p.read_text()
t = re.sub(r"import \{[^}]*\} from '\./modules/(products|categories|reviews|uploads)[^']*';\n", '', t)
t = re.sub(r"\n\s*(Products|Categories|Reviews|Uploads)Module,", '', t)
add_imp = (
  "import { AuthModule } from './modules/auth/auth.module';\n"
  "import { UsersModule } from './modules/users/users.module';\n"
  "import { FirebaseAdminModule } from './firebase/firebase-admin.module';\n"
  "import { NotificationsModule } from './modules/notifications/notifications.module';\n"
)
t = t.replace("@Module(", add_imp + "\n@Module(", 1)
t = re.sub(r"imports:\s*\[", "imports: [\n    AuthModule,\n    UsersModule,\n    FirebaseAdminModule,\n    NotificationsModule,", t, count=1)
p.write_text(t)
PY

# 6. .env.docker : on garde seulement les variables utiles (valeurs copiées, jamais affichées)
KEEP='NODE_ENV|DATABASE_URL|REDIS_HOST|REDIS_PORT|REDIS_PASSWORD|JWT_ACCESS_SECRET|JWT_REFRESH_SECRET|JWT_ACCESS_EXPIRES_IN|JWT_REFRESH_EXPIRES_IN|COOKIE_SECURE|CORS_ORIGIN|FRONTEND_URL|API_URL|ADMIN_EMAILS|FIREBASE_PROJECT_ID|FIREBASE_CLIENT_EMAIL|FIREBASE_PRIVATE_KEY|SENTRY_DSN|NODE_OPTIONS'
{ echo "PORT=3002"; grep -E "^($KEEP)=" backend/.env.docker; } > $S/.env.docker
git check-ignore -q $S/.env.docker || echo "ATTENTION : $S/.env.docker n'est pas ignoré par git, ne le commite pas"

# 7. package.json : dépendances du backend (versions identiques) sans Stripe/Supabase/mail
python3 - <<'PY'
import json, pathlib
b = json.load(open('backend/package.json'))
p = json.load(open('services/identity/package.json'))
drop = {'stripe', '@supabase/supabase-js', 'nodemailer', '@nestjs-modules/mailer'}
p['name'] = 'identity'
p['dependencies'] = {k: v for k, v in b['dependencies'].items() if k not in drop}
pathlib.Path('services/identity/package.json').write_text(json.dumps(p, indent=2) + '\n')
PY

# 8. docker-compose : on clone le bloc catalog en identity (port 3002)
python3 - <<'PY'
import re, pathlib
p = pathlib.Path('docker-compose.yml'); t = p.read_text()
m = re.search(r"^  catalog:\n(?:(?:    .*|)\n)+", t, re.M)
assert m, "bloc 'catalog:' introuvable dans docker-compose.yml"
blk = m.group(0)
new = blk.replace('catalog', 'identity').replace('3001', '3002')
t = t.replace(blk, blk.rstrip('\n') + '\n\n' + new, 1)
t = re.sub(r"^(\s*)- catalog\n", lambda k: k.group(0) + k.group(1) + "- identity\n", t, flags=re.M)
p.write_text(t)
PY

# 9. nginx : un seul bloc identity par server, placé avant "location /api/"
python3 - <<'PY2'
import re, pathlib
p = pathlib.Path('nginx/nginx.conf'); t = p.read_text()
blk = ("{i}location ~ ^/api/(auth|users)(/|$) {{\n"
       "{i}    client_max_body_size 6m;\n"
       "{i}    proxy_pass http://identity:3002;\n"
       "{i}}}\n\n")
t, n = re.subn(r"^([ \t]*)location /api/ \{", lambda m: blk.format(i=m.group(1)) + m.group(0), t, flags=re.M)
assert n, "aucun 'location /api/' trouvé dans nginx/nginx.conf"
print("nginx.conf :", n, "bloc(s) identity inséré(s)")
p.write_text(t)
PY2

# 10. Lockfile + vérification (install, prisma generate, compilation) dans un conteneur
docker run --rm -i --security-opt label=disable \
  -e NODE_OPTIONS=--no-network-family-autoselection \
  -v "$PWD/$S":/app -w /app docker.io/library/node:22-alpine sh -e <<'EOF'
npm install --no-audit --no-fund
npx prisma generate
npx tsc --noEmit -p tsconfig.build.json
echo "COMPILATION OK"
EOF

echo
echo "OK. Vérifie avec : git status --short && git diff docker-compose.yml"
echo "Puis : docker compose up -d --build identity && docker compose restart nginx"
