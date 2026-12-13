import { OnWorkerEvent, Processor, WorkerHost, InjectQueue } from '@nestjs/bullmq';
import { Job, Queue } from 'bullmq';
import { Logger } from '@nestjs/common';
import { InvoiceStorageService } from '../storage/invoice-storage.service';
import { generateInvoicePdf } from '../pdf/invoice-pdf';
import { OrderEmailJobData, OrderSnapshot } from '../types/order-snapshot';

@Processor('invoices')
export class InvoiceProcessor extends WorkerHost {
  private readonly logger = new Logger(InvoiceProcessor.name);

  constructor(
    private readonly storage: InvoiceStorageService,
    @InjectQueue('emails') private readonly emailsQueue: Queue,
  ) {
    super();
  }

  async process(job: Job<{ order?: OrderSnapshot }>): Promise<void> {
    const order = job.data?.order;
    if (!order?.orderId) {
      this.logger.error(
        `Job ${job.id} sans instantané de commande (ancien format {orderId} ?), facture ignorée`,
      );
      return;
    }

    const pdfBuffer = await generateInvoicePdf(order);
    await this.storage.uploadInvoice(order.orderId, pdfBuffer);
    this.logger.log(`Facture uploadée pour la commande ${order.orderId}`);

    const data: OrderEmailJobData = {
      order,
      invoiceBase64: pdfBuffer.toString('base64'),
    };
    await this.emailsQueue.add('send-order-confirmation', data, {
      attempts: 3,
      backoff: { type: 'exponential', delay: 5000 },
      removeOnComplete: true,
      removeOnFail: false,
    });
  }

  @OnWorkerEvent('failed')
  onFailed(job: Job, error: Error) {
    this.logger.error(`Job 'generate-invoice' échoué: ${error.message}`);
  }
}
