/**
 * Utility function to conditionally join CSS classes together
 */
export function cn(...classes) {
  return classes.filter(Boolean).join(' ');
}
