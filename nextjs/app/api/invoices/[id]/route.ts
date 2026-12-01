import { ApiError, handle, json, parseId, readBody, refreshSite, valid } from "@/lib/api";
import { deleteInvoice, getInvoice, updateInvoice } from "@/lib/data";
import { validateInvoiceUpdate } from "@/lib/validation";

type Context = RouteContext<"/api/invoices/[id]">;

/** GET /api/invoices/:id — one invoice with its customer and products. */
export async function GET(_request: Request, ctx: Context) {
  return handle(async () => {
    const invoice = await getInvoice(parseId((await ctx.params).id, "Fatura"));
    if (!invoice) throw new ApiError("Fatura bulunamadı.", 404);
    return json(invoice);
  });
}

/**
 * PUT /api/invoices/:id — change an invoice's date, amount and products.
 * Body: { tarih: "YYYY-MM-DD", tutar, urunler: [urunNo, ...] }
 * urunler replaces the product list (satin_alir): added products lower stock,
 * removed ones put it back. The customer stays the same and tutar is saved
 * as given. 409 if a product is out of stock or the customer already bought it.
 */
export async function PUT(request: Request, ctx: Context) {
  return handle(async () => {
    const faturaNo = parseId((await ctx.params).id, "Fatura");
    await updateInvoice(faturaNo, valid(validateInvoiceUpdate(await readBody(request))));
    refreshSite();
    return json(await getInvoice(faturaNo));
  });
}

/**
 * DELETE /api/invoices/:id — cancel an invoice: removes its satin_alir rows,
 * returns the stock and deletes the fatura row.
 */
export async function DELETE(_request: Request, ctx: Context) {
  return handle(async () => {
    await deleteInvoice(parseId((await ctx.params).id, "Fatura"));
    refreshSite();
    return new Response(null, { status: 204 });
  });
}
