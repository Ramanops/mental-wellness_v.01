import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma.service';

@Injectable()
export class JournalService {
  constructor(private prisma: PrismaService) {}

  // CREATE ENTRY
  async create(userId: string, content: string, moodTag?: string) {
    return this.prisma.journalEntry.create({
      data: {
        userId,
        content,
        moodTag,
      },
    });
  }

  // GET ALL USER ENTRIES
  async findAll(userId: string) {
    return this.prisma.journalEntry.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
    });
  }

  // UPDATE ENTRY
  async update(userId: string, id: string, content: string, moodTag?: string) {
    return this.prisma.journalEntry.updateMany({
      where: {
        id,
        userId,
      },
      data: {
        content,
        moodTag,
      },
    });
  }

  // DELETE ENTRY
  async delete(userId: string, id: string) {
    return this.prisma.journalEntry.deleteMany({
      where: {
        id,
        userId,
      },
    });
  }
}
