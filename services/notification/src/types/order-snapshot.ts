// Contrat entre le producteur (monolithe) et ce worker.
export interface OrderSnapshot {
  orderId: string;
  createdAt: string; // ISO 8601
  customerName: string;
  customerEmail: string;
  totalAmount: number;
  items: { name: string; quantity: number; unitPrice: number }[];
}

export interface OrderEmailJobData {
  order: OrderSnapshot;
  // TODO(DevOps/SQS) : limite 256 Ko par message -> passer la clé S3 au lieu du base64
  invoiceBase64?: string;
}
