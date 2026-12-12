import { useEffect, useState } from 'react';
import { Tabs } from 'tgui-core/components';

export type ScrollSpyHeader = {
  element: HTMLElement | null;
  name: string;
  level: number;
};
export type ScrollSpyTabsProps = {
  headings: ScrollSpyHeader[];
  root: HTMLElement | null;
};

type FlatScrollSpyHeader = Pick<ScrollSpyHeader, 'element' | 'name'> & {
  level: number;
};

/**
 *
 * @param headings
 */
export const ScrollSpyTabs = (
  props: ScrollSpyTabsProps & React.ComponentProps<typeof Tabs.Tab>,
) => {
  const { headings, root, ...rest } = props;

  const [activeId, setActiveId] = useState<HTMLElement | null>(null);

  useEffect(() => {
    // Get our root scroller (breaks if they're different but they aren't so w/e)
    if (!root) {
      return;
    }

    // Get our HTML elements
    const targets = headings
      .map(({ element }) => element)
      .filter((el) => el !== null);
    // Construct a map from ID to level for later
    const levelMap = new Map(
      headings.map(({ element, level }) => [element, level]),
    );

    if (!targets.length) {
      return;
    }
    // Main update handler for the IntersectionObserver
    const updateActive = () => {
      const rootTop = root.getBoundingClientRect().top;

      const current = targets
        .filter((el) => {
          const rect = el.getBoundingClientRect();
          return rect.top <= rootTop && rect.bottom > rootTop;
        })
        .sort((a, b) => {
          const depth = (levelMap.get(b) ?? 0) - (levelMap.get(a) ?? 0);
          return (
            depth ||
            b.getBoundingClientRect().top - a.getBoundingClientRect().top
          );
        })[0];

      if (current) {
        setActiveId(current);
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
  }, [headings, root]);

  const goToSection = (heading: ScrollSpyHeader) => {
    if (heading.element) {
      heading.element.scrollIntoView({
        behavior: 'smooth',
        block: 'start',
      });
      setActiveId(heading.element);
    }
  };

  return (
    <Tabs fill vertical>
      {headings.map((v) => (
        <Tabs.Tab
          key={v.name}
          selected={v.element === activeId}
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
