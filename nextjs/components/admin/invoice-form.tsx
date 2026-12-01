"use client";

import Link from "next/link";
import { useActionState } from "react";
import { SubmitButton } from "@/components/submit-button";
import { FormError, inputClass, labelClass } from "@/components/ui";
import { formatPrice } from "@/lib/format";
import { multiValue, type Customer, type FormState, type InvoiceDetail, type Product } from "@/lib/types";

type Action = (prev: FormState, formData: FormData) => Promise<FormState>;

/**
 * Create mode (`customers` given): pick a customer and products; the amount
 * and date are set automatically. Edit mode (`invoice` given): change the
 * date, amount and products of an existing invoice.
 */
export function InvoiceForm({
  action,
  products,
  customers,
  invoice,
}: {
  action: Action;
  products: Product[];
  customers?: Customer[];
  invoice?: InvoiceDetail;
}) {
  const [state, formAction] = useActionState(action, {});
  const selected = new Set(
    (multiValue(state.values, "urunler") ?? invoice?.urunler.map((p) => String(p.urunNo)) ?? []).map(Number),
  );
  const onInvoice = new Set(invoice?.urunler.map((p) => p.urunNo));

  return (
    <form action={formAction} className="max-w-2xl space-y-5 rounded-xl border border-zinc-200 bg-white p-6">
      {invoice ? (
        <>
          <div className="grid gap-5 sm:grid-cols-2">
            <div>
              <label htmlFor="tarih" className={labelClass}>
                Tarih
              </label>
              <input
                id="tarih"
                name="tarih"
                type="date"
                required
                defaultValue={state.values?.tarih ?? invoice.tarih}
                className={inputClass}
              />
            </div>
            <div>
              <label htmlFor="tutar" className={labelClass}>
                Tutar (₺)
              </label>
              <input
                id="tutar"
                name="tutar"
                type="number"
                step="0.01"
                min="0"
                required
                defaultValue={state.values?.tutar ?? invoice.tutar}
                className={inputClass}
              />
            </div>
          </div>
          <p className="text-sm text-zinc-600">
            Müşteri:{" "}
            {invoice.musteri ? `${invoice.musteri.ad} (${invoice.musteri.kimlikNo})` : "—"}. Tutar girdiğiniz
            değerle kaydedilir; ürünleri değiştirirseniz tutarı kendiniz güncelleyin.
          </p>
        </>
      ) : (
        <div>
          <label htmlFor="kimlikNo" className={labelClass}>
            Müşteri
          </label>
          {customers && customers.length > 0 ? (
            <select
              id="kimlikNo"
              name="kimlikNo"
              required
              defaultValue={state.values?.kimlikNo ?? ""}
              className={inputClass}
            >
              <option value="" disabled>
                Müşteri seçin
              </option>
              {customers.map((c) => (
                <option key={c.kimlikNo} value={c.kimlikNo}>
                  {c.ad} ({c.kimlikNo})
                </option>
              ))}
            </select>
          ) : (
            <p className="text-sm text-zinc-500">
              Henüz müşteri yok.{" "}
              <Link href="/admin/customers/new" className="text-indigo-600 hover:underline">
                Müşteri ekleyin
              </Link>
            </p>
          )}
        </div>
      )}

      <fieldset>
        <legend className={labelClass}>Ürünler</legend>
        <div className="grid gap-2 sm:grid-cols-2">
          {products.map((p) => {
            const unavailable = p.stokMiktari < 1 && !onInvoice.has(p.urunNo);
            return (
              <label
                key={p.urunNo}
                className={`flex items-center gap-2 rounded-lg border border-zinc-200 px-3 py-2 text-sm ${
                  unavailable ? "opacity-50" : "hover:bg-zinc-50"
                }`}
              >
                <input
                  type="checkbox"
                  name="urunler"
                  value={p.urunNo}
                  defaultChecked={selected.has(p.urunNo)}
                  disabled={unavailable}
                  className="h-4 w-4 accent-indigo-600"
                />
                <span className="flex-1">
                  {p.marka} {p.model}
                  <span className="block text-xs text-zinc-500">
                    {formatPrice(p.birimFiyati)} · {unavailable ? "stokta yok" : `stok ${p.stokMiktari}`}
                  </span>
                </span>
              </label>
            );
          })}
        </div>
      </fieldset>

      <FormError message={state.error} />

      <div className="flex items-center gap-3 border-t border-zinc-100 pt-5">
        <SubmitButton>{invoice ? "Değişiklikleri kaydet" : "Faturayı oluştur"}</SubmitButton>
        <Link
          href={invoice ? `/admin/invoices/${invoice.faturaNo}` : "/admin/invoices"}
          className="text-sm text-zinc-600 hover:text-zinc-900"
        >
          Vazgeç
        </Link>
      </div>
    </form>
  );
}
