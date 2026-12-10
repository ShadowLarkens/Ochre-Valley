//////////////////////////
// GENERATED CODE START //
//////////////////////////
/*GENERATED*/
//////////////////////////
// GENERATED CODE END   //
//////////////////////////

export type VorePanelKey = keyof typeof VorePanelDataSchema;
export type VorePanelResponseFor<K extends VorePanelKey> = z.infer<
  (typeof VorePanelDataSchema)[K]
>;

type UnionToIntersection<U> = (
  U extends unknown
    ? (value: U) => void
    : never
) extends (value: infer I) => void
  ? I
  : never;

export type CombinedVorePanelResponse<K extends readonly VorePanelKey[]> =
  UnionToIntersection<VorePanelResponseFor<K[number]>>;
