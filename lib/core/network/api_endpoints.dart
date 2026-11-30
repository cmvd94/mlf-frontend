class ApiEndpoints {
  // Authentication
  static const String login = '/admin/auth/login';
  static const String clientLogin = '/client/auth/login';
  static const String changePassword = '/admin/auth/change-password';
  static const String logout = '/admin/auth/logout';
  static const String logoutAll = '/admin/auth/logout-all';

  // Admin CRUD (matches backend CRUDAdminUserController routes)
  static const String staticData = '/admin/static-data';
  static const String createAdmin = '/admin/crud/create-admin';
  static const String getAdminList = '/admin/crud/get-user-list';
  static const String updateIsActiveAdmin = '/admin/crud/update-is-active-user';
  static String getAdminById(String id) => '/admin/crud/get-a-user/$id';
  static String updateAdmin(String id) => '/admin/crud/update-admin/$id';
  static String deleteAdmin(String id) => '/admin/crud/delete-admin/$id';

  // Godown CRUD (matches backend GodownController routes)
  static const String createGodown = '/admin/godown/create';
  static const String getGodownList = '/admin/godown/get-godown-list';
  static const String updateIsActiveGodown = '/admin/godown/update-is-active';
  static const String eligibleGodownAdmins = '/admin/godown/eligible-admins';
  static String getGodownById(String id) => '/admin/godown/get-a-godown/$id';
  static String updateGodown(String id) => '/admin/godown/update/$id';
  static String deleteGodown(String id) => '/admin/godown/delete/$id';

  // Account & Inventory Masters
  static const String masters = '/admin/account-inventory/masters';
  
  static const String createParty = '/admin/account-inventory/party/create';
  static const String getPartyList = '/admin/account-inventory/party/list';
  static String updateParty(String id) => '/admin/account-inventory/party/update/$id';
  static String deleteParty(String id) => '/admin/account-inventory/party/delete/$id';

  static const String createPurchaseType = '/admin/account-inventory/purchase-type/create';
  static const String getPurchaseTypeList = '/admin/account-inventory/purchase-type/list';
  static String updatePurchaseType(String id) => '/admin/account-inventory/purchase-type/update/$id';
  static String deletePurchaseType(String id) => '/admin/account-inventory/purchase-type/delete/$id';

  static const String createSalesType = '/admin/account-inventory/sales-type/create';
  static const String getSalesTypeList = '/admin/account-inventory/sales-type/list';
  static String updateSalesType(String id) => '/admin/account-inventory/sales-type/update/$id';
  static String deleteSalesType(String id) => '/admin/account-inventory/sales-type/delete/$id';

  static const String createUom = '/admin/account-inventory/uom/create';
  static const String getUomList = '/admin/account-inventory/uom/list';
  static String updateUom(String id) => '/admin/account-inventory/uom/update/$id';
  static String deleteUom(String id) => '/admin/account-inventory/uom/delete/$id';

  static const String createPerUnit = '/admin/account-inventory/per-unit/create';
  static const String getPerUnitList = '/admin/account-inventory/per-unit/list';
  static String updatePerUnit(String id) => '/admin/account-inventory/per-unit/update/$id';
  static String deletePerUnit(String id) => '/admin/account-inventory/per-unit/delete/$id';

  static const String createItemGroup = '/admin/account-inventory/item-group/create';
  static const String getItemGroupList = '/admin/account-inventory/item-group/list';
  static String updateItemGroup(String id) => '/admin/account-inventory/item-group/update/$id';
  static String deleteItemGroup(String id) => '/admin/account-inventory/item-group/delete/$id';

  static const String createItem = '/admin/account-inventory/item/create';
  static const String getItemList = '/admin/account-inventory/item/list';
  static String updateItem(String id) => '/admin/account-inventory/item/update/$id';
  static String deleteItem(String id) => '/admin/account-inventory/item/delete/$id';

  static const String createHsnCode = '/admin/account-inventory/hsn-code/create';
  static const String getHsnCodeList = '/admin/account-inventory/hsn-code/list';
  static String updateHsnCode(String id) => '/admin/account-inventory/hsn-code/update/$id';
  static String deleteHsnCode(String id) => '/admin/account-inventory/hsn-code/delete/$id';

  // Purchase Entries
  static const String createPurchase = '/admin/purchase/create';
  static const String getPurchaseList = '/admin/purchase/list';
  static String getPurchaseById(String id) => '/admin/purchase/get-a-purchase/$id';
  static String updatePurchase(String id) => '/admin/purchase/update/$id';
  static String deletePurchase(String id) => '/admin/purchase/delete/$id';

  // Stock Summary (Tally Stock View)
  static const String stockSummary = '/admin/stock-summary';
  static String groupStockSummary(String groupId) => '/admin/stock-summary/group/$groupId';

  // Stock Transfer / Inventory Transfer
  static const String createStockTransfer = '/admin/stock-transfer/create';
  static const String getStockTransferList = '/admin/stock-transfer/list';
  static const String availableStockForTransfer = '/admin/stock-transfer/available-stock';
  static String getStockTransferById(String id) => '/admin/stock-transfer/$id';
  static String updateStockTransfer(String id) => '/admin/stock-transfer/update/$id';
  static String deleteStockTransfer(String id) => '/admin/stock-transfer/delete/$id';

  // Process Program
  static const String createProcessProgram = '/admin/process-program/create';
  static const String getProcessProgramList = '/admin/process-program/list';
  static String getProcessProgramById(String id) => '/admin/process-program/$id';
  static String updateProcessProgram(String id) => '/admin/process-program/update/$id';
  static String deleteProcessProgram(String id) => '/admin/process-program/delete/$id';

  // Delivery Challan (Aliases for backward compatibility)
  static const String createDeliveryChallan = createProcessProgram;
  static const String getDeliveryChallanList = getProcessProgramList;
  static String getDeliveryChallanById(String id) => getProcessProgramById(id);
  static String updateDeliveryChallan(String id) => updateProcessProgram(id);
  static String deleteDeliveryChallan(String id) => deleteProcessProgram(id);

  // Sales Entries
  static const String createSale = '/admin/sale/create';
  static const String getSaleList = '/admin/sale/list';
  static const String availableStockForSale = '/admin/sale/available-stock';
  static String getSaleById(String id) => '/admin/sale/get-a-sale/$id';
  static String updateSale(String id) => '/admin/sale/update/$id';
  static String deleteSale(String id) => '/admin/sale/delete/$id';

  // Debit Note Entries
  static const String createDebitNote = '/admin/debit-note/create';
  static const String getDebitNoteList = '/admin/debit-note/list';
  static const String availableStockForDebitNote = '/admin/debit-note/available-stock';
  static String getDebitNoteById(String id) => '/admin/debit-note/get-a-debit-note/$id';
  static String updateDebitNote(String id) => '/admin/debit-note/update/$id';
  static String deleteDebitNote(String id) => '/admin/debit-note/delete/$id';

  // Credit Note Entries
  static const String createCreditNote = '/admin/credit-note/create';
  static const String getCreditNoteList = '/admin/credit-note/list';
  static String getCreditNoteById(String id) => '/admin/credit-note/get-a-credit-note/$id';
  static String updateCreditNote(String id) => '/admin/credit-note/update/$id';
  static String deleteCreditNote(String id) => '/admin/credit-note/delete/$id';

  // Proforma Invoice Entries
  static const String createProformaInvoice = '/admin/proforma-invoice/create';
  static const String getProformaInvoiceList = '/admin/proforma-invoice/list';
  static const String availableStockForProformaInvoice = '/admin/proforma-invoice/available-stock';
  static String getProformaInvoiceById(String id) => '/admin/proforma-invoice/get-a-proforma-invoice/$id';
  static String updateProformaInvoice(String id) => '/admin/proforma-invoice/update/$id';
  static String deleteProformaInvoice(String id) => '/admin/proforma-invoice/delete/$id';

  // Purchase Order Entries
  static const String createPurchaseOrder = '/admin/purchase-order/create';
  static const String getPurchaseOrderList = '/admin/purchase-order/list';
  static String getPurchaseOrderById(String id) => '/admin/purchase-order/get-a-purchase-order/$id';
  static String updatePurchaseOrder(String id) => '/admin/purchase-order/update/$id';
  static String deletePurchaseOrder(String id) => '/admin/purchase-order/delete/$id';
}
