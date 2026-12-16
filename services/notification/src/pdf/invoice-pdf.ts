import PDFDocument from 'pdfkit';
import { OrderSnapshot } from '../types/order-snapshot';

export function generateInvoicePdf(order: OrderSnapshot): Promise<Buffer> {
  return new Promise((resolve, reject) => {
    const doc = new PDFDocument({ margin: 50 });
    const chunks: Buffer[] = [];

    doc.on('data', (chunk: Buffer) => chunks.push(chunk));
    doc.on('end', () => resolve(Buffer.concat(chunks)));
    doc.on('error', reject);

    doc.fontSize(20).text('Facture', { align: 'center' });
    doc.moveDown();
    doc.fontSize(10).text(`Commande #${order.orderId}`);
    doc.text(`Date : ${new Date(order.createdAt).toLocaleDateString('fr-FR')}`);
    doc.text(`Client : ${order.customerName}`);
    doc.moveDown();

    doc.fontSize(12).text('Détail de la commande', { underline: true });
    doc.moveDown(0.5);

    order.items.forEach((item) => {
      const lineTotal = item.unitPrice * item.quantity;
      doc
        .fontSize(10)
        .text(
          `${item.name}  x${item.quantity}  —  ${item.unitPrice.toFixed(2)} €  =  ${lineTotal.toFixed(2)} €`,
        );
    });

    doc.moveDown();
    doc.fontSize(12).text(`Total : ${order.totalAmount.toFixed(2)} €`, {
      align: 'right',
    });

    doc.end();
  });
}
