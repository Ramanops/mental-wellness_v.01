import { Controller, Get, Req } from '@nestjs/common';
import { MoodService } from './mood.service';

@Controller('moods')
export class MoodController {
  constructor(private readonly moodService: MoodService) {}

  @Get('history')
  async getHistory(@Req() req) {
    const userId = req.user.sub;
    return this.moodService.getAllMoods(userId);
  }
}