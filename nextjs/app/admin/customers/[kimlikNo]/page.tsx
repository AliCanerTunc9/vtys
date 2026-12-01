import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { Suspense } from "react";
import { CustomerForm } from "@/components/admin/customer-form";
import { PageHeader } from "@/components/admin/page-header";
import { TableSkeleton } from "@/components/ui";
import { updateCustomer } from "@/lib/actions";
import { getCustomer } from "@/lib/data";

export const metadata: Metadata = { title: "Müşteriyi düzenle" };

export default function EditCustomerPage({ params }: PageProps<"/admin/customers/[kimlikNo]">) {
  return (
    <>
      <PageHeader title="Müşteriyi düzenle" />
      <Suspense fallback={<TableSkeleton rows={3} />}>
        <EditCustomerForm params={params} />
      </Suspense>
    </>
  );
}

async function EditCustomerForm({ params }: { params: PageProps<"/admin/customers/[kimlikNo]">["params"] }) {
  const { kimlikNo } = await params;
  const customer = await getCustomer(kimlikNo);
  if (!customer) notFound();
  return <CustomerForm action={updateCustomer.bind(null, customer.kimlikNo)} customer={customer} />;
}
