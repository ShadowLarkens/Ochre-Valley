import { useLayoutEffect, useMemo, useRef, useState } from 'react';
import { resolveAsset } from 'tgui/assets';
import { useBackendStrict } from 'tgui/backend';
import {
  Connections,
  type Coordinates,
} from 'tgui/interfaces/common/Connections';
import { NODE_TYPE_TO_ATTRIBUTE } from 'tgui/interfaces/VorePanel/constants';
import type { BellyData, Data } from 'tgui/interfaces/VorePanel/types';
import { InfinitePlane, Section } from 'tgui-core/components';
import { BellyCard } from './BellyCard';
import type { ConnectionDragState } from './ConnectionNode';

export const VoreAutotransferFlowchart = () => {
  const { data } = useBackendStrict<Data>();
  const { our_bellies } = data;

  if (!our_bellies?.length || !our_bellies[0].interactions) {
    return (
      <Section fill title="Autotransfer">
        Error: No belly data found
      </Section>
    );
  }

  return <VoreAutotransferFlowchartContent our_bellies={our_bellies} />;
};

const measureNodes = (
  plane: HTMLElement,
  pan: { x: number; y: number },
  scale: number,
) => {
  const planeRect = plane.getBoundingClientRect();
  const positions: Record<string, Coordinates> = {};

  plane.querySelectorAll<HTMLElement>('[data-node-id]').forEach((element) => {
    const id = element.dataset.nodeId;
    if (!id) return;

    const rect = element.getBoundingClientRect();

    positions[id] = {
      x: (rect.left - planeRect.left - pan.x) / scale,
      y: (rect.top - planeRect.top - pan.y) / scale,
    };
  });

  return positions;
};

export const VoreAutotransferFlowchartContent = (props: {
  our_bellies: BellyData[];
}) => {
  const { act } = useBackendStrict();
  const { our_bellies } = props;
  const planeRef = useRef<HTMLDivElement>(null);
  const [scale, setScale] = useState(1);
  const [pan, setPan] = useState({ x: 0, y: 0 });
  const [nodes, setNodes] = useState<Record<string, Coordinates>>({});
  const [connectionDrag, setConnectionDrag] = useState<{
    src: string;
    clientX: number;
    clientY: number;
  } | null>(null);

  useLayoutEffect(() => {
    const plane = planeRef.current;
    if (!plane) return;

    const positions = measureNodes(plane, pan, scale);
    setNodes(positions);
    // Hey so I'm breaking React rules deliberately:
    // If we react to scale, everything breaks, because tgui-core changes pan's
    // internal state during scale without informing us in any way
  }, [our_bellies, pan]);

  const connections = useMemo(() => {
    const transferLinks = [];

    for (const belly of our_bellies) {
      if (belly.interactions?.interactions.escapable) {
        for (const tl of [
          [belly.interactions.interactions.transferlocation, 'primary'],
          [
            belly.interactions.interactions.transferlocation_secondary,
            'secondary',
          ],
        ]) {
          if (tl[0]) {
            transferLinks.push({
              from: belly.ref,
              to: our_bellies.find((v) => v.name === tl[0])?.ref,
              type: tl[1],
            });
          }
        }
      }
    }

    let inProgress = null;
    const plane = planeRef.current;
    if (connectionDrag && plane) {
      const planeRect = plane.getBoundingClientRect();
      const { src, clientX, clientY } = connectionDrag;

      inProgress = {
        from: nodes[src],
        to: {
          x: (clientX - planeRect.left - pan.x) / scale,
          y: (clientY - planeRect.top - pan.y) / scale,
        },
      };
    }

    return [
      ...transferLinks.map((v) => ({
        from: nodes[`${v.from}/${v.type}`],
        to: nodes[`${v.to}/in`],
      })),
      ...(inProgress ? [inProgress] : []),
    ];
  }, [our_bellies, nodes, connectionDrag]);

  const onNodePointerDown = (
    drag: ConnectionDragState,
    e: React.PointerEvent,
  ) => {
    setConnectionDrag({
      src: `${drag.bellyRef}/${drag.nodeId}`,
      clientX: e.clientX,
      clientY: e.clientY,
    });
  };

  const onNodePointerMove = (
    drag: ConnectionDragState,
    e: React.PointerEvent,
  ) => {
    setConnectionDrag({
      src: `${drag.bellyRef}/${drag.nodeId}`,
      clientX: e.clientX,
      clientY: e.clientY,
    });
  };

  const onNodePointerUp = (
    drag: ConnectionDragState,
    target?: string | null,
  ) => {
    setConnectionDrag(null);
    const attribute = NODE_TYPE_TO_ATTRIBUTE[drag.nodeId];

    if (!target) {
      if (attribute) {
        act('set_attribute_remote', {
          ref: drag.bellyRef,
          attribute,
          val: null,
        });
      }
      return;
    }

    const targetParts = target.split('/');
    const targetBellyRef = targetParts[0];
    const targetType = targetParts[1];

    if (targetBellyRef === drag.bellyRef || targetType !== 'in' || !attribute) {
      return;
    }

    act('set_attribute_remote', {
      ref: drag.bellyRef,
      attribute,
      val: targetBellyRef,
    });
  };

  return (
    <Section fill title="Autotransfer" ref={planeRef}>
      <InfinitePlane
        width="100%"
        height="100%"
        imageWidth={900}
        backgroundImage={resolveAsset('grid_background.png')}
        initialLeft={0}
        initialTop={0}
        onBackgroundMoved={(x, y) => setPan({ x, y })}
        onZoomChange={setScale}
        id="VorePanel__InfinitePlane"
      >
        <Connections connections={connections} lineWidth={2} zLayer={100} />
        {our_bellies.map((v, i) => {
          return (
            <BellyCard
              key={v.ref}
              data={v}
              scale={scale}
              onNodePointerDown={onNodePointerDown}
              onNodePointerMove={onNodePointerMove}
              onNodePointerUp={onNodePointerUp}
            />
          );
        })}
      </InfinitePlane>
    </Section>
  );
};
