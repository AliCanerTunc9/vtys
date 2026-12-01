import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { Suspense } from "react";
import { InvoiceForm } from "@/components/admin/invoice-form";
import { PageHeader } from "@/components/admin/page-header";
import { TableSkeleton } from "@/components/ui";
import { updateInvoice } from "@/lib/actions";
import { getInvoice, getProducts } from "@/lib/data";

export const metadata: Metadata = { title: "Faturayı düzenle" };

export default function EditInvoicePage({ params }: PageProps<"/admin/invoices/[id]/edit">) {
  return (
    <>
      <PageHeader title="Faturayı düzenle" />
      <Suspense fallback={<TableSkeleton rows={6} />}>
        <EditInvoiceForm params={params} />
      </Suspense>
    </>
  );
}

async function EditInvoiceForm({ params }: { params: PageProps<"/admin/invoices/[id]/edit">["params"] }) {
  const { id } = await params;
  const faturaNo = Number(id);
  const invoice = Number.isInteger(faturaNo) && faturaNo > 0 ? await getInvoice(faturaNo) : undefined;
  if (!invoice) notFound();
  const products = await getProducts();
  return <InvoiceForm action={updateInvoice.bind(null, invoice.faturaNo)} products={products} invoice={invoice} />;
}
