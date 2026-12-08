import { inputClass, labelClass } from "@/components/ui";

/**
 * A single phone input named "telefon" (sirket_telefon / musteri_telefon are
 * 1:1 with their owner). Set `required` where a number is mandatory.
 */
export function PhoneInput({
  defaultValue,
  required = false,
  label = "Telefon numarası",
}: {
  defaultValue: string;
  required?: boolean;
  label?: string;
}) {
  return (
    <div>
      <label htmlFor="telefon" className={labelClass}>
        {label}
        {!required && <span className="font-normal text-zinc-400"> (isteğe bağlı)</span>}
      </label>
      <input
        id="telefon"
        name="telefon"
        type="tel"
        inputMode="tel"
        autoComplete="tel"
        maxLength={32}
        required={required}
        defaultValue={defaultValue}
        placeholder="0532 123 45 67"
        className={inputClass}
      />
    </div>
  );
}
