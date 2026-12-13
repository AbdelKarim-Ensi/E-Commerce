import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient } from '@supabase/supabase-js';

const INVOICES_BUCKET_NAME = 'invoices';

@Injectable()
export class InvoiceStorageService {
  private readonly logger = new Logger(InvoiceStorageService.name);
  private readonly supabase: ReturnType<typeof createClient>;

  constructor(private readonly config: ConfigService) {
    this.supabase = createClient(
      this.config.get<string>('SUPABASE_URL')!,
      this.config.get<string>('SUPABASE_SECRET_KEY')!,
    );
  }

  // TODO(DevOps) : remplacer Supabase par S3 (même chemin `${orderId}.pdf`)
  async uploadInvoice(orderId: string, pdfBuffer: Buffer): Promise<string> {
    const path = `${orderId}.pdf`;
    const { error } = await this.supabase.storage
      .from(INVOICES_BUCKET_NAME)
      .upload(path, pdfBuffer, { contentType: 'application/pdf', upsert: true });

    if (error) {
      this.logger.error(`Échec upload facture: ${error.message}`);
      throw new Error(`Échec de l'upload de la facture ${orderId}: ${error.message}`);
    }
    return path;
  }
}
