export enum Category {
  Prey = 'Prey',
  Pred = 'Pred',
  Both = 'Prey & Pred',
  Other = 'Other',
}

export const AllCategories = [
  Category.Both,
  Category.Pred,
  Category.Prey,
  Category.Other,
];

export enum PrefType {
  Toggle = 'Toggle',
  Number = 'Number',
  Dropdown = 'Dropdown',
}
