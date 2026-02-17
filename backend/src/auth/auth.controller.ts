import { Controller, Post, Body } from '@nestjs/common';
import { AuthService } from './auth.service';
import { Public } from './public.decorator';

@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  // PUBLIC REGISTER
  @Public()
  @Post('register')
  async register(@Body() body: any) {
    const { name, email, password } = body;
    return this.authService.register(name, email, password);
  }

  // PUBLIC LOGIN
  @Public()
  @Post('login')
  async login(@Body() body: any) {
    const { email, password } = body;
    return this.authService.login(email, password);
  }
}
