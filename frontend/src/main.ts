import { bootstrapApplication } from '@angular/platform-browser';
import { provideHttpClient } from '@angular/common/http';
import { TrabajoSocialApp } from './trabajo-social';

bootstrapApplication(TrabajoSocialApp, { providers: [provideHttpClient()] })
  .catch(error => console.error(error));
