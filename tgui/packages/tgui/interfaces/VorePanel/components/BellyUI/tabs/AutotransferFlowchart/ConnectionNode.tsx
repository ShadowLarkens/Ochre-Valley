import { useRef } from 'react';

export type ConnectionDragState = {
  pointerId: unknown;
  bellyRef: string;
  nodeId: string;
};

export type ConnectionNodeProps = {
  bellyRef: string;
  nodeId: string;
  onPointerDown?: (v: ConnectionDragState, e: React.PointerEvent) => void;
  onPointerMove?: (v: ConnectionDragState, e: React.PointerEvent) => void;
  onPointerUp?: (v: ConnectionDragState, target?: string | null) => void;
};

export const ConnectionNode = (props: ConnectionNodeProps) => {
  const dragRef = useRef<ConnectionDragState>(null);

  const onPointerDown: React.PointerEventHandler = (e) => {
    e.stopPropagation();
    e.preventDefault();

    dragRef.current = {
      pointerId: e.pointerId,
      bellyRef: props.bellyRef,
      nodeId: props.nodeId,
    };

    e.currentTarget.setPointerCapture(e.pointerId);
    props.onPointerDown?.(dragRef.current, e);
  };

  const onPointerMove: React.PointerEventHandler = (e) => {
    const drag = dragRef.current;
    if (!drag || drag.pointerId !== e.pointerId) return;
    props.onPointerMove?.(drag, e);
  };

  const onPointerUp: React.PointerEventHandler = (e) => {
    const drag = dragRef.current;
    if (!drag || drag.pointerId !== e.pointerId) return;

    const hit = document.elementFromPoint(e.clientX, e.clientY);
    const targetPoint = hit?.closest('[data-node-id]');
    props.onPointerUp?.(drag, targetPoint?.getAttribute('data-node-id'));

    dragRef.current = null;
  };

  // TODO: Make a svg circle!
  return (
    <span
      data-node-id={`${props.bellyRef}/${props.nodeId}`}
      onPointerDown={onPointerDown}
      onPointerMove={onPointerMove}
      onPointerUp={onPointerUp}
    >
      ⭕
    </span>
  );
};
