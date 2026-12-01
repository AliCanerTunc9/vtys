"use client";

import Link from "next/link";
import { useActionState } from "react";
import { PhoneListInput } from "@/components/phone-list-input";
import { SubmitButton } from "@/components/submit-button";
import { FormError, inputClass, labelClass } from "@/components/ui";
import { multiValue, type Customer, type FormState } from "@/lib/types";

type Action = (prev: FormState, formData: FormData) => Promise<FormState>;

export function CustomerForm({ action, customer }: { action: Action; customer?: Customer }) {
  const [state, formAction] = useActionState(action, {});
  const value = (key: "kimlikNo" | "ad" | "adres") => state.values?.[key] ?? customer?.[key] ?? "";
  const phones = multiValue(state.values, "telefonlar") ?? customer?.telefonlar ?? [];

  return (
    <form action={formAction} className="max-w-xl space-y-5 rounded-xl border border-zinc-200 bg-white p-6">
      <div>
        <label htmlFor="kimlikNo" className={labelClass}>
          T.C. kimlik no
        </label>
        {customer ? (
          // kimlik_no is the primary key, so it can't be edited.
          <input id="kimlikNo" value={customer.kimlikNo} readOnly className={`${inputClass} bg-zinc-50 font-mono text-zinc-500`} />
        ) : (
          <input
            id="kimlikNo"
            name="kimlikNo"
            required
            inputMode="numeric"
            pattern="\d{11}"
            maxLength={11}
            title="11 haneli T.C. kimlik numarası"
            defaultValue={value("kimlikNo")}
            className={`${inputClass} font-mono`}
          />
        )}
      </div>
      <div>
        <label htmlFor="ad" className={labelClass}>
          Ad soyad
        </label>
        <input id="ad" name="ad" required maxLength={150} defaultValue={value("ad")} className={inputClass} />
      </div>
      <div>
        <label htmlFor="adres" className={labelClass}>
          Adres
        </label>
        <textarea id="adres" name="adres" rows={2} maxLength={255} defaultValue={value("adres")} className={inputClass} />
      </div>
      <PhoneListInput key={phones.join("\n")} initial={phones} />

      <FormError message={state.error} />

      <div className="flex items-center gap-3 border-t border-zinc-100 pt-5">
        <SubmitButton>{customer ? "Değişiklikleri kaydet" : "Müşteriyi ekle"}</SubmitButton>
        <Link href="/admin/customers" className="text-sm text-zinc-600 hover:text-zinc-900">
          Vazgeç
        </Link>
      </div>
    </form>
  );
}
