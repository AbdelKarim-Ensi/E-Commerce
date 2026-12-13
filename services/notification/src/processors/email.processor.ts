import { OnWorkerEvent, Processor, WorkerHost } from '@nestjs/bullmq';
import { Job } from 'bullmq';
import { Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { renderOrderConfirmationEmail } from '../templates/order-confirmation.template';
import { OrderEmailJobData } from '../types/order-snapshot';

@Processor('emails')
export class EmailProcessor extends WorkerHost {
  private readonly logger = new Logger(EmailProcessor.name);
  private readonly apiKey: string;
  private readonly fromAddress: string;
  private readonly fromName: string;
  private static readonly BREVO_API_URL = 'https://api.brevo.com/v3/smtp/email';

  constructor(private readonly config: ConfigService) {
    super();
    this.apiKey = this.config.get<string>('BREVO_API_KEY') ?? '';
    this.fromAddress =
      this.config.get<string>('SMTP_FROM') ?? 'no-reply@ecommerce.local';
    this.fromName = this.config.get<string>('BREVO_SENDER_NAME') ?? 'TechGear';

    if (!this.apiKey && this.config.get<string>('NODE_ENV') !== 'test') {
      this.logger.error(
        'BREVO_API_KEY manquante : les emails de confirmation de commande ne pourront pas être envoyés',
      );
    }
  }

  async process(job: Job<Partial<OrderEmailJobData>>): Promise<void> {
    const { order, invoiceBase64 } = job.data;
    if (!order?.orderId) {
      this.logger.error(`Job ${job.id} sans instantané de commande, email ignoré`);
      return;
    }

    const { subject, html } = renderOrderConfirmationEmail({
      customerName: order.customerName,
      orderId: order.orderId,
      items: order.items,
      totalAmount: order.totalAmount,
    });

    const attachment = invoiceBase64
      ? [{ name: `facture-${order.orderId}.pdf`, content: invoiceBase64 }]
      : undefined;

    try {
      const response = await fetch(EmailProcessor.BREVO_API_URL, {
        method: 'POST',
        headers: {
          Accept: 'application/json',
          'Content-Type': 'application/json',
          'api-key': this.apiKey,
        },
        body: JSON.stringify({
          sender: { email: this.fromAddress, name: this.fromName },
          to: [{ email: order.customerEmail }],
          subject,
          htmlContent: html,
          ...(attachment ? { attachment } : {}),
        }),
      });

      if (!response.ok) {
        const errorBody = await response.text();
        throw new Error(`Brevo API a répondu ${response.status}: ${errorBody}`);
      }

      this.logger.log(
        `Email envoyé à ${order.customerEmail} pour la commande ${order.orderId}`,
      );
    } catch (error) {
      this.logger.error(
        `Échec de l'envoi de l'email de confirmation à ${order.customerEmail}: ${(error as Error).message}`,
        (error as Error).stack,
      );
      throw error;
    }
  }

  @OnWorkerEvent('failed')
  onFailed(job: Job<Partial<OrderEmailJobData>>, error: Error) {
    this.logger.error(
      `Job 'send-email' échoué pour la commande ${job.data?.order?.orderId}: ${error.message}`,
    );
  }

  @OnWorkerEvent('completed')
  onCompleted(job: Job<Partial<OrderEmailJobData>>) {
    this.logger.log(
      `Job 'send-email' complété pour la commande ${job.data?.order?.orderId}`,
    );
  }
}
