import {
  Body,
  Controller,
  Get,
  HttpCode,
  Post,
  UsePipes,
  Version,
} from '@nestjs/common';

import { AppService } from './app.service';
import { SendMessageDto, SendMessageSchema } from './dto/send-message.dto';
import { Public } from './guards/auth/auth.decorator';
import { SchemaValidationPipe } from './pipes/schema-validation/schema-validation.pipe';

@Controller()
export class AppController {
  constructor(private readonly appService: AppService) {}

  @Public()
  @Get()
  getHello(): string {
    return this.appService.getHello();
  }

  @Version('1')
  @Public()
  @Get()
  healthCheck(): string {
    return this.appService.healthCheck();
  }

  @Public()
  @Get('test')
  async testDB(): Promise<unknown> {
    return await this.appService.testDB();
  }

  @Post()
  // @UseGuards(AuthGuard) in case of doing specif authguard protections
  @UsePipes(new SchemaValidationPipe(SendMessageSchema))
  @HttpCode(200)
  async sendMessage(@Body() body: SendMessageDto): Promise<string> {
    return await this.appService.sendMessage(body.message);
  }
}
