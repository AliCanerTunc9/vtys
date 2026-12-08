import type { Metadata } from "next";
import { CustomerForm } from "@/components/admin/customer-form";
import { PageHeader } from "@/components/admin/page-header";
import { createCustomer } from "@/lib/actions";

export const metadata: Metadata = { title: "Yeni müşteri" };

export default function NewCustomerPage() {
  return (
    <>
      <PageHeader title="Yeni müşteri" description="musteri ve musteri_telefon (1:1) tablolarına kayıt ekleyin" />
      <CustomerForm action={createCustomer} />
    </>
  );
}
