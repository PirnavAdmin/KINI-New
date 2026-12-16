import SuggestionCards from "./SuggestionCards";

export default function QuickActions({ items = [], onPick, variant = "default" }) {
  return <SuggestionCards suggestions={items} onPick={onPick} variant={variant} />;
}
