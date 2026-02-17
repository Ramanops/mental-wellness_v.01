import {
  Injectable,
  UnauthorizedException,
  InternalServerErrorException,
} from '@nestjs/common';
import * as bcrypt from 'bcrypt';
import { JwtService } from '@nestjs/jwt';
import { PrismaService } from '../prisma.service';

@Injectable()
export class AuthService {
  constructor(
    private prisma: PrismaService,
    private jwtService: JwtService,
  ) {}

  // REGISTER
  async register(name: string, email: string, password: string) {
    try {
      const hash = await bcrypt.hash(password, 12);

      return await this.prisma.user.create({
        data: {
          name,
          email,
          passwordHash: hash,
        },
      });
    } catch (error) {
      console.error('REGISTER ERROR:', error);
      throw new InternalServerErrorException('Could not register user');
    }
  }

  // LOGIN
  async login(email: string, password: string) {
    try {
      const user = await this.prisma.user.findUnique({
        where: { email },
      });

      // USER NOT FOUND
      if (!user) {
        throw new UnauthorizedException('Invalid credentials');
      }

      // PASSWORD CHECK
      const passwordMatch = await bcrypt.compare(password, user.passwordHash);

      if (!passwordMatch) {
        throw new UnauthorizedException('Invalid credentials');
      }

      // CREATE JWT TOKEN
      const payload = { sub: user.id, email: user.email };
      const token = await this.jwtService.signAsync(payload);

      return {
        access_token: token,
        user: {
          id: user.id,
          name: user.name,
          email: user.email,
        },
      };
    } catch (error) {
      if (error instanceof UnauthorizedException) throw error;

      console.error('LOGIN ERROR:', error);
      throw new InternalServerErrorException('Login failed');
    }
  }
}
