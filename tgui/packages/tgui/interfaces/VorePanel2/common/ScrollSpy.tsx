import { useEffect, useState } from 'react';
import { Tabs } from 'tgui-core/components';

export type ScrollSpyHeader = {
  id: string;
  name: string;
  children?: ScrollSpyHeader[];
};
export type ScrollSpyTabsProps = {
  headings: ScrollSpyHeader[];
};

type FlatScrollSpyHeader = Pick<ScrollSpyHeader, 'id' | 'name'> & {
  level: number;
};

const flatten = (
  items: ScrollSpyHeader[],
  level = 0,
): FlatScrollSpyHeader[] => {
  return items.flatMap(({ id, name, children = [] }) => [
    { id, name, level },
    ...flatten(children, level + 1),
  ]);
};

const getScrollRoot = (element: HTMLElement): HTMLElement | null => {
  let ancestor = element.parentElement;

  while (ancestor) {
    const { overflowY } = getComputedStyle(ancestor);
    const canScroll =
      /(auto|scroll|overlay)/.test(overflowY) &&
      ancestor.scrollHeight > ancestor.clientHeight;

    if (canScroll) return ancestor;
    ancestor = ancestor.parentElement;
  }

  // null means the document viewport
  return null;
};

/**
 *
 * @param headings
 */
export const ScrollSpyTabs = (
  props: ScrollSpyTabsProps & React.ComponentProps<typeof Tabs.Tab>,
) => {
  const { headings, ...rest } = props;
  const flattened = flatten(props.headings);

  const [activeId, setActiveId] = useState('');

  useEffect(() => {
    // Get our HTML elements
    const targets = flattened
      .map(({ id }) => document.getElementById(id))
      .filter((el) => el !== null);
    // Construct a map from ID to level for later
    const levelById = new Map(flattened.map(({ id, level }) => [id, level]));
    // Get our root scroller (breaks if they're different but they aren't so w/e)
    const root = getScrollRoot(targets[0])!;

    // Main update handler for the IntersectionObserver
    const updateActive = () => {
      const rootTop = root.getBoundingClientRect().top;

      const current = targets
        .filter((el) => {
          const rect = el.getBoundingClientRect();
          return rect.top <= rootTop && rect.bottom > rootTop;
        })
        .sort((a, b) => {
          const depth = (levelById.get(b.id) ?? 0) - (levelById.get(a.id) ?? 0);
          return (
            depth ||
            b.getBoundingClientRect().top - a.getBoundingClientRect().top
          );
        })[0];

      if (current) {
        setActiveId(current.id);
      }
    };

    // Make our observer
    const observer = new IntersectionObserver(updateActive, {
      root,
      threshold: 0,
    });

    targets.forEach((target) => {
      observer.observe(target);
    });
    updateActive();

    return () => observer.disconnect();
  }, [flattened]);

  const goToSection = (heading: ScrollSpyHeader) => {
    const element = document.getElementById(heading.id);
    if (element) {
      element.scrollIntoView({
        behavior: 'smooth',
        block: 'start',
      });
      setActiveId(heading.id);
    }
  };

  return (
    <Tabs fill vertical>
      {flattened.map((v) => (
        <Tabs.Tab
          key={v.name}
          selected={v.id === activeId}
          onClick={() => goToSection(v)}
          ml={v.level * 2}
          {...rest}
        >
          {v.name}
        </Tabs.Tab>
      ))}
    </Tabs>
  );
};
