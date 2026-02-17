import {
  Controller,
  Get,
  Post,
  Put,
  Delete,
  Body,
  Param,
  Req,
  UseGuards,
} from '@nestjs/common';
import { JournalService } from './journal.service';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';

@UseGuards(JwtAuthGuard)
@Controller('journal')
export class JournalController {
  constructor(private readonly journalService: JournalService) {}

  // CREATE ENTRY
  @Post()
  async create(
    @Req() req,
    @Body() body: { content: string; moodTag?: string },
  ) {
    const userId: string = req.user.sub;

    return this.journalService.create(
      userId,
      body.content,
      body.moodTag,
    );
  }

  // GET ALL ENTRIES
  @Get()
  async findAll(@Req() req) {
    const userId: string = req.user.sub;
    return this.journalService.findAll(userId);
  }

  // UPDATE ENTRY
  @Put(':id')
  async update(
    @Req() req,
    @Param('id') id: string,
    @Body() body: { content: string; moodTag?: string },
  ) {
    const userId: string = req.user.sub;

    return this.journalService.update(
      userId,
      id,              // ✅ DO NOT convert to number
      body.content,
      body.moodTag,
    );
  }

  // DELETE ENTRY
  @Delete(':id')
  async delete(@Req() req, @Param('id') id: string) {
    const userId: string = req.user.sub;

    return this.journalService.delete(userId, id); // ✅ string id
  }
}
