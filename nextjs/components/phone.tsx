/** Shows a phone number as a tel: link, or a dash when there is none. */
export function Phone({ phone, className = "" }: { phone: string | null; className?: string }) {
  if (!phone) return <span className={className}>—</span>;
  return (
    <a href={`tel:${phone.replace(/[^\d+]/g, "")}`} className={`whitespace-nowrap hover:text-indigo-600 ${className}`}>
      {phone}
    </a>
  );
}
