import { useEffect, useState } from 'react';
import { Tabs } from 'tgui-core/components';

export type ScrollSpyHeader = {
  element: React.RefObject<HTMLElement | null>;
  name: string;
  level: number;
};

export type ScrollSpyTabsProps = {
  headings: ScrollSpyHeader[];
  root: React.RefObject<HTMLElement | null>;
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
    if (!root.current) {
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
      if (!root.current) {
        return;
      }

      const rootTop = root.current.getBoundingClientRect().top;

      const current = targets
        .filter((el) => {
          const rect = el.current?.getBoundingClientRect();
          return rect && rect.top <= rootTop && rect.bottom > rootTop;
        })
        .sort((a, b) => {
          const depth = (levelMap.get(b) ?? 0) - (levelMap.get(a) ?? 0);
          return (
            depth ||
            b.current!.getBoundingClientRect().top -
              a.current!.getBoundingClientRect().top
          );
        })[0];

      if (current) {
        setActiveId(current.current);
      }
    };

    // Make our observer
    const observer = new IntersectionObserver(updateActive, {
      root: root.current,
      threshold: 0,
    });

    targets.forEach((target) => {
      if (target.current) {
        observer.observe(target.current);
      }
    });
    updateActive();

    return () => observer.disconnect();
  }, [headings, root]);

  const goToSection = (heading: ScrollSpyHeader) => {
    if (heading.element?.current) {
      heading.element.current.scrollIntoView({
        behavior: 'smooth',
        block: 'start',
      });
      setActiveId(heading.element.current);
    }
  };

  return (
    <Tabs fill vertical>
      {headings.map((v) => (
        <Tabs.Tab
          key={v.name}
          selected={v.element.current === activeId}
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
