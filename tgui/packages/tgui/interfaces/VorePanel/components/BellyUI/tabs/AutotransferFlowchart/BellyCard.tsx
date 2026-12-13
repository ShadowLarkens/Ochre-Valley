import { useRef, useState } from 'react';
import { useBackendStrict } from 'tgui/backend';
import {
  intentMappings,
  interactionModes,
} from 'tgui/interfaces/VorePanel/constants';
import type { BellyData } from 'tgui/interfaces/VorePanel/types';
import {
  Box,
  Divider,
  Icon,
  LabeledList,
  NumberInput,
  Stack,
} from 'tgui-core/components';
import { formatTime } from 'tgui-core/format';
import { VorePanelEditDropdown } from '../../../editors/VorePanelEditDropdown';
import { VorePanelEditSwitch } from '../../../editors/VorePanelEditSwitch';
import { type ConnectionDragState, ConnectionNode } from './ConnectionNode';

export const BellyCard = (props: {
  data: BellyData;
  scale: number;
  onNodePointerDown?: (v: ConnectionDragState, e: React.PointerEvent) => void;
  onNodePointerMove?: (v: ConnectionDragState, e: React.PointerEvent) => void;
  onNodePointerUp?: (v: ConnectionDragState, target?: string | null) => void;
}) => {
  const { act } = useBackendStrict();
  const { data, scale, onNodePointerDown, onNodePointerMove, onNodePointerUp } =
    props;
  const { autotransfer, interactions, graph_pos } = data.interactions!;

  const [pos, setPos] = useState(graph_pos);
  const dragRef = useRef<Record<string, any>>(null);
  const frameRef = useRef<any>(null);
  const cardRef = useRef<HTMLDivElement>(null);

  const onPointerDown: React.PointerEventHandler = (e) => {
    if (e.button !== 0) return; // LMB Only

    e.preventDefault();
    e.stopPropagation();

    dragRef.current = {
      pointerId: e.pointerId,
      startX: e.clientX,
      startY: e.clientY,
      x: pos[0],
      y: pos[1],
    };

    e.currentTarget.setPointerCapture(e.pointerId);
  };

  const onPointerMove: React.PointerEventHandler = (e) => {
    const drag = dragRef.current;
    if (!drag || e.pointerId !== drag.pointerId) return;

    const x = drag.x + (e.clientX - drag.startX) / scale;
    const y = drag.y + (e.clientY - drag.startY) / scale;

    // Coalesce updates to at most one per animation frame.
    cancelAnimationFrame(frameRef.current!);
    frameRef.current = requestAnimationFrame(() => {
      cardRef.current!.style.transform = `translate3d(${x - drag.x}px, ${y - drag.y}px, 0)`;
    });

    drag.nextPos = [x, y];
  };

  const onPointerUp: React.PointerEventHandler = (e) => {
    const drag = dragRef.current;
    if (!drag || e.pointerId !== drag.pointerId) return;

    cancelAnimationFrame(frameRef.current);
    const nextPos = drag.nextPos ?? [drag.x, drag.y];

    dragRef.current = null;
    cardRef.current!.style.transform = '';
    setPos(nextPos); // Persist final position in React state

    act('set_attribute_remote', {
      ref: data.ref,
      attribute: 'b_graph_pos',
      x: nextPos[0],
      y: nextPos[1],
    });
  };

  return (
    <div
      key={data.ref}
      ref={cardRef}
      style={{
        backgroundImage:
          'linear-gradient(to bottom, var(--color-base-start) 0%, var(--color-base-end) 80%)',
        boxShadow: '8px 8px 8px rgb(0 0 0 / 15%)',
        height: `${
          11 +
          (interactions.escapable ? 4 : 0) +
          (autotransfer.autotransfer_enabled ? 10 : 0)
        }rem`,
        width: '25rem',
        position: 'absolute',
        left: `${pos[0]}px`,
        top: `${pos[1]}px`,
      }}
    >
      <Box width="100%" height="100%">
        {/* Fake-window drag handle */}
        <div
          onPointerDown={onPointerDown}
          onPointerMove={onPointerMove}
          onPointerUp={onPointerUp}
          style={{ padding: '0.5rem' }}
        >
          <Stack justify="space-between">
            <Stack.Item bold fontSize={1.1}>
              {data.name}
            </Stack.Item>
            <Stack.Item>
              <Icon name="grip" />
            </Stack.Item>
          </Stack>
        </div>
        <Divider />
        {/* Actual content */}
        <Stack m={0.5} vertical>
          <Stack.Item>
            <ConnectionNode
              bellyRef={data.ref}
              nodeId="in"
              onPointerDown={onNodePointerDown}
              onPointerMove={onNodePointerMove}
              onPointerUp={onNodePointerUp}
            />{' '}
            - In
          </Stack.Item>
          {/* Interactions */}
          <Stack.Item>
            <Box bold fontSize={1.05}>
              Interactions
            </Box>
            <VorePanelEditDropdown
              icon={interactions.escapable ? 'toggle-on' : 'toggle-off'}
              editMode={true}
              action="set_attribute_remote"
              remote={data.ref}
              subAction="b_escapable"
              entry={
                interactionModes[interactions.escapable].displayText ??
                'Disabled'
              }
              options={interactionModes}
              color={interactions.escapable ? 'green' : 'red'}
              tooltip={
                <Stack vertical>
                  <Stack.Item>
                    These control how your belly responds to someone using
                    'resist' while inside you. You can switch between the
                    default behavior or giving prey intent-based options. The
                    percent chance to trigger each is listed below, and you can
                    change them to whatever you see fit. Setting them to 0% will
                    disable the possibility of that interaction. These only
                    function as long as interactions are turned on in general.
                    Keep in mind, the 'belly mode' interactions (digest/absorb)
                    will affect all prey in that belly: if multiple could
                    trigger at the same time, only the first in the order of
                    'Escape &gt; Transfer &gt; Absorb &gt; Digest' will occur.
                  </Stack.Item>
                  <Stack.Item>
                    <Box bold>Intent mappings:</Box>
                    {intentMappings.map(({ label, color, description }) => (
                      <Box key={label}>
                        <Box inline color={color}>
                          {label}
                        </Box>
                        : {description}
                      </Box>
                    ))}
                  </Stack.Item>
                </Stack>
              }
            />
          </Stack.Item>
          {interactions.escapable ? (
            <Stack.Item>
              <Box
                style={{
                  display: 'grid',
                  gridTemplateColumns: 'max-content 1fr max-content',
                  gap: '0.5rem',
                }}
              >
                {/* Primary */}
                <Stack.Item>Primary Transfer Chance</Stack.Item>
                <Stack.Item grow>
                  <NumberInput fluid format={(v) => `${v}%`} value={0} />
                </Stack.Item>
                <Stack.Item>
                  -{' '}
                  <ConnectionNode
                    bellyRef={data.ref}
                    nodeId="primary"
                    onPointerDown={onNodePointerDown}
                    onPointerMove={onNodePointerMove}
                    onPointerUp={onNodePointerUp}
                  />
                </Stack.Item>
                {/* Secondary */}
                <Stack.Item>Secondary Transfer Chance</Stack.Item>
                <Stack.Item grow>
                  <NumberInput fluid format={(v) => `${v}%`} value={0} />
                </Stack.Item>
                <Stack.Item>
                  -{' '}
                  <ConnectionNode
                    bellyRef={data.ref}
                    nodeId="secondary"
                    onPointerDown={onNodePointerDown}
                    onPointerMove={onNodePointerMove}
                    onPointerUp={onNodePointerUp}
                  />
                </Stack.Item>
              </Box>
            </Stack.Item>
          ) : null}
          {/* Autotransfer */}
          <Stack.Item>
            <Stack>
              <Stack.Item grow>
                <Box inline bold fontSize={1.05}>
                  Autotransfer
                </Box>
              </Stack.Item>
              <Stack.Item>
                <VorePanelEditSwitch
                  action="set_attribute_remote"
                  subAction="b_autotransfer_enabled"
                  remote={data.ref}
                  editMode={true}
                  active={!!autotransfer.autotransfer_enabled}
                  tooltip={
                    'Allows you to setup auto transfer options for this belly. So that prey is automatically moved depending on a timer or content count.'
                  }
                />
              </Stack.Item>
            </Stack>
          </Stack.Item>
          {autotransfer.autotransfer_enabled ? (
            <Stack.Item>
              <LabeledList>
                <LabeledList.Item label="Time">
                  <NumberInput
                    fluid
                    format={(v) => formatTime(v, 'short')}
                    value={100}
                  />
                </LabeledList.Item>
                <LabeledList.Item label="Min Amount">
                  <NumberInput fluid value={1} />
                </LabeledList.Item>
                <LabeledList.Item label="Max Amount">
                  <NumberInput fluid value={1} />
                </LabeledList.Item>
              </LabeledList>
            </Stack.Item>
          ) : null}
        </Stack>
      </Box>
    </div>
  );
};
