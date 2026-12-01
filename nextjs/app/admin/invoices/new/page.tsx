import type { Metadata } from "next";
import { Suspense } from "react";
import { InvoiceForm } from "@/components/admin/invoice-form";
import { PageHeader } from "@/components/admin/page-header";
import { TableSkeleton } from "@/components/ui";
import { createInvoice } from "@/lib/actions";
import { getCustomers, getProducts } from "@/lib/data";

export const metadata: Metadata = { title: "Yeni fatura" };

export default function NewInvoicePage() {
  return (
    <>
      <PageHeader
        title="Yeni fatura"
        description="Bir müşteri için fatura ve satin_alir kayıtları oluşturun; stok her ürün için 1 düşer"
      />
      <Suspense fallback={<TableSkeleton rows={6} />}>
        <NewInvoiceForm />
      </Suspense>
    </>
  );
}

async function NewInvoiceForm() {
  const [customers, products] = await Promise.all([getCustomers(), getProducts()]);
  return <InvoiceForm action={createInvoice} customers={customers} products={products} />;
}
