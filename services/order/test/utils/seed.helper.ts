// AJOUT : helpers de données pour le service order (pas de login local)
import { JwtService } from '@nestjs/jwt';
import { Role } from '@prisma/client';
import { randomUUID } from 'crypto';
import { readFileSync } from 'fs';
import { PrismaService } from '../../src/prisma/prisma.service';

export async function createTestUser(prisma: PrismaService, role: Role) {
  const email = `e2e-${role.toLowerCase()}-${randomUUID()}@test.local`;
  const user = await prisma.user.create({
    data: { email, role, emailVerified: true },
  });

  const token = new JwtService().sign(
    { sub: user.id, email, role },
    {
      privateKey: readFileSync(process.env.JWT_PRIVATE_KEY_PATH!, 'utf8'),
      algorithm: 'RS256',
      expiresIn: '15m',
    },
  );

  return { user, email, cookie: `access_token=${token}` };
}

export async function createTestCategory(prisma: PrismaService) {
  const suffix = randomUUID().slice(0, 8);
  return prisma.category.create({
    data: { name: `E2E Category ${suffix}`, slug: `e2e-category-${suffix}` },
  });
}

export async function cleanupTestData(
  prisma: PrismaService,
  ids: { userIds?: string[]; categoryIds?: string[] },
) {
  const userIds = ids.userIds ?? [];
  const categoryIds = ids.categoryIds ?? [];
  // OrderItem est supprimé en cascade avec Order
  await prisma.order.deleteMany({ where: { userId: { in: userIds } } });
  await prisma.product.deleteMany({
    where: { categoryId: { in: categoryIds } },
  });
  await prisma.category.deleteMany({ where: { id: { in: categoryIds } } });
  await prisma.user.deleteMany({ where: { id: { in: userIds } } });
}
