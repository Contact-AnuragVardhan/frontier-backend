// The public map displays Universal School Choice; other previously approved
// policy categories remain available for explicit research questions only.
export const SCHOOL_CHOICE_CATEGORY = "Universal School Choice";
export function normalizeChoiceCategory(category) {
  const requested = typeof category === "string" ? category.trim() : "";
  return /^(?:universal )?school choice$|^(?:education savings accounts?|esa[s]?|school vouchers?|vouchers?|school choice programs?|find choice)$/i.test(requested)
    ? SCHOOL_CHOICE_CATEGORY : requested;
}
export function policyCollectionLabel(policy) {
  return policy.category === SCHOOL_CHOICE_CATEGORY || policy.categories?.includes(SCHOOL_CHOICE_CATEGORY)
    ? "Find Choice" : "Retained policy record";
}
