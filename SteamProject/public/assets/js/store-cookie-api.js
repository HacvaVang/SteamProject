(() => {
  "use strict";

  const csrfToken = document.querySelector('meta[name="csrf-token"]')?.content || "";

  async function request(url, payload) {
    const response = await fetch(url, {
      method: payload ? "POST" : "GET",
      credentials: "same-origin",
      headers: payload
        ? {
            "Content-Type": "application/json",
            "X-CSRF-Token": csrfToken,
          }
        : {},
      body: payload ? JSON.stringify(payload) : undefined,
    });

    const result = await response.json();
    if (!response.ok || !result.ok) {
      throw new Error(result.message || `Request failed (${response.status}).`);
    }
    return result;
  }

  window.storeCookieApi = Object.freeze({
    syncCart: (items) => request("/cart/sync", { items }),
    checkout: () => request("/cart/checkout", {}),
    listAdminProducts: () => request("/api/admin/products"),
    createProduct: (product) =>
      request("/api/admin/products", { action: "create", ...product }),
    updateProduct: (id, changes) =>
      request("/api/admin/products", { action: "update", id, ...changes }),
    deleteProduct: (id) =>
      request("/api/admin/products", { action: "delete", id }),
    listAdminCarts: () => request("/api/admin/commerce?resource=carts"),
    updateAdminCart: (id, status) =>
      request("/api/admin/commerce", { type: "cart", action: "update", id, status }),
    deleteAdminCart: (id) =>
      request("/api/admin/commerce", { type: "cart", action: "delete", id }),
    listAdminOrders: () => request("/api/admin/commerce?resource=orders"),
    updateAdminOrder: (id, status) =>
      request("/api/admin/commerce", { type: "order", action: "update", id, status }),
    deleteAdminOrder: (id) =>
      request("/api/admin/commerce", { type: "order", action: "delete", id }),
  });
})();
