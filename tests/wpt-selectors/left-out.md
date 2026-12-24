# What is left out of the web platform tests

This list is written by `scripts/selectors/extract.mjs`, with the tests at commit `7b578f6372269ffbc590c59e89072c7aaacaf017`. It names each file and each case that is not in the data next to it, and says why.

## Files

### A person must act (1 file)

- `css/selectors/hover-001-manual.html`

### A picture: it is compared with the picture of another page (345 files)

- `css/selectors/caret-color-visited-inheritance.html`
- `css/selectors/child-indexed-no-parent.html`
- `css/selectors/dir-pseudo-in-has.html`
- `css/selectors/dir-pseudo-update-document-element.html`
- `css/selectors/dir-selector-auto-direction-change-001.html`
- `css/selectors/dir-selector-change-001.html`
- `css/selectors/dir-selector-change-002.html`
- `css/selectors/dir-selector-change-003.html`
- `css/selectors/dir-selector-change-004.html`
- `css/selectors/dir-selector-ltr-001.html`
- `css/selectors/dir-selector-ltr-002.html`
- `css/selectors/dir-selector-ltr-003.html`
- `css/selectors/dir-selector-rtl-001.html`
- `css/selectors/dir-selector-white-space-001.html`
- `css/selectors/dir-style-01a.html`
- `css/selectors/dir-style-01b.html`
- `css/selectors/dir-style-02a.html`
- `css/selectors/dir-style-02b.html`
- `css/selectors/dir-style-03a.html`
- `css/selectors/dir-style-03b.html`
- `css/selectors/dir-style-04.html`
- `css/selectors/featureless-001.html`
- `css/selectors/featureless-002.html`
- `css/selectors/featureless-003.html`
- `css/selectors/featureless-004.html`
- `css/selectors/featureless-005.html`
- `css/selectors/first-letter-flag-001.html`
- `css/selectors/first-line-bidi-001.html`
- `css/selectors/first-line-bidi-002.html`
- `css/selectors/floating-first-letter-05d0.html`
- `css/selectors/floating-first-letter-feff.html`
- `css/selectors/focus-within-001.html`
- `css/selectors/focus-within-002.html`
- `css/selectors/focus-within-003.html`
- `css/selectors/focus-within-004.html`
- `css/selectors/focus-within-005.html`
- `css/selectors/focus-within-006.html`
- `css/selectors/focus-within-007.html`
- `css/selectors/focus-within-008.html`
- `css/selectors/focus-within-010.html`
- `css/selectors/focus-within-011.html`
- `css/selectors/focus-within-012.html`
- `css/selectors/focus-within-013.html`
- `css/selectors/focus-within-shadow-001.html`
- `css/selectors/focus-within-shadow-002.html`
- `css/selectors/focus-within-shadow-003.html`
- `css/selectors/focus-within-shadow-004.html`
- `css/selectors/focus-within-shadow-005.html`
- `css/selectors/focus-within-shadow-006.html`
- `css/selectors/focus-within-shadow-007.html`
- `css/selectors/focus-within-shadow-008.html`
- `css/selectors/has-display-none-checked.html`
- `css/selectors/has-featureless-mixed.html`
- `css/selectors/has-style-sharing-001.html`
- `css/selectors/has-style-sharing-002.html`
- `css/selectors/has-style-sharing-003.html`
- `css/selectors/has-style-sharing-004.html`
- `css/selectors/has-style-sharing-005.html`
- `css/selectors/has-style-sharing-006.html`
- `css/selectors/has-style-sharing-007.html`
- `css/selectors/has-style-sharing-pseudo-001.html`
- `css/selectors/has-style-sharing-pseudo-002.html`
- `css/selectors/has-style-sharing-pseudo-003.html`
- `css/selectors/has-style-sharing-pseudo-004.html`
- `css/selectors/has-style-sharing-pseudo-005.html`
- `css/selectors/has-style-sharing-pseudo-006.html`
- `css/selectors/has-style-sharing-pseudo-007.html`
- `css/selectors/has-style-sharing-pseudo-008.html`
- `css/selectors/has-visited.html`
- `css/selectors/historical-xmlid.xht`
- `css/selectors/i18n/lang-pseudo-class-across-shadow-boundaries.html`
- `css/selectors/invalidation/any-link-attribute-removal.html`
- `css/selectors/invalidation/class-id-attr.html`
- `css/selectors/invalidation/dir-pseudo-class-in-has.html`
- `css/selectors/invalidation/has-append-first-node.html`
- `css/selectors/invalidation/has-pseudo-element.html`
- `css/selectors/invalidation/has-sibling-propagation.html`
- `css/selectors/invalidation/has-with-nth-child-sibling-remove.html`
- `css/selectors/invalidation/lang-pseudo-class-in-has-document-element.html`
- `css/selectors/invalidation/lang-pseudo-class-in-has-multiple-document-elements.html`
- `css/selectors/invalidation/lang-pseudo-class-in-has-xhtml.xhtml`
- `css/selectors/invalidation/lang-pseudo-class-in-has.html`
- `css/selectors/invalidation/negated-always-matches-negated-first-of-type-when-ancestor-changes.html`
- `css/selectors/invalidation/negated-always-matches-negated-last-of-type-when-ancestor-changes.html`
- `css/selectors/invalidation/negated-first-of-type-in-nonsubject-position.html`
- `css/selectors/invalidation/negated-has-in-nonsubject-position.html`
- `css/selectors/invalidation/negated-is-always-matches-negated-first-of-type-when-ancestor-changes.html`
- `css/selectors/invalidation/negated-is-always-matches-negated-last-of-type-when-ancestor-changes.html`
- `css/selectors/invalidation/negated-is-never-matches-negated-first-of-type-when-ancestor-changes.html`
- `css/selectors/invalidation/negated-is-never-matches-negated-last-of-type-when-ancestor-changes.html`
- `css/selectors/invalidation/negated-last-of-type-invalidation.html`
- `css/selectors/invalidation/negated-negated-first-of-type-when-ancestor-changes.html`
- `css/selectors/invalidation/negated-negated-last-of-type-when-ancestor-changes.html`
- `css/selectors/invalidation/negated-never-matches-negated-first-of-type-when-ancestor-changes.html`
- `css/selectors/invalidation/negated-never-matches-negated-last-of-type-when-ancestor-changes.html`
- `css/selectors/invalidation/negated-nth-child-when-ancestor-changes.html`
- `css/selectors/invalidation/negated-nth-last-child-when-ancestor-changes.html`
- `css/selectors/invalidation/nth-child-containing-ancestor.html`
- `css/selectors/invalidation/nth-child-in-shadow-root.html`
- `css/selectors/invalidation/nth-child-of-attr-largedom.html`
- `css/selectors/invalidation/nth-child-of-attr.html`
- `css/selectors/invalidation/nth-child-of-class-prefix.html`
- `css/selectors/invalidation/nth-child-of-class.html`
- `css/selectors/invalidation/nth-child-of-has.html`
- `css/selectors/invalidation/nth-child-of-id-prefix.html`
- `css/selectors/invalidation/nth-child-of-ids.html`
- `css/selectors/invalidation/nth-child-of-in-ancestor.html`
- `css/selectors/invalidation/nth-child-of-in-is.html`
- `css/selectors/invalidation/nth-child-of-in-shadow-root.html`
- `css/selectors/invalidation/nth-child-of-is.html`
- `css/selectors/invalidation/nth-child-of-pseudo-class.html`
- `css/selectors/invalidation/nth-child-of-sibling.html`
- `css/selectors/invalidation/nth-child-when-ancestor-changes.html`
- `css/selectors/invalidation/nth-child-when-sibling-changes.html`
- `css/selectors/invalidation/nth-last-child-containing-ancestor.html`
- `css/selectors/invalidation/nth-last-child-in-shadow-root.html`
- `css/selectors/invalidation/nth-last-child-of-attr.html`
- `css/selectors/invalidation/nth-last-child-of-class-prefix.html`
- `css/selectors/invalidation/nth-last-child-of-class.html`
- `css/selectors/invalidation/nth-last-child-of-has.html`
- `css/selectors/invalidation/nth-last-child-of-id-prefix.html`
- `css/selectors/invalidation/nth-last-child-of-ids.html`
- `css/selectors/invalidation/nth-last-child-of-in-ancestor.html`
- `css/selectors/invalidation/nth-last-child-of-in-is.html`
- `css/selectors/invalidation/nth-last-child-of-in-shadow-root.html`
- `css/selectors/invalidation/nth-last-child-of-is.html`
- `css/selectors/invalidation/nth-last-child-of-pseudo-class.html`
- `css/selectors/invalidation/nth-last-child-of-sibling.html`
- `css/selectors/invalidation/nth-last-child-when-ancestor-changes.html`
- `css/selectors/invalidation/nth-last-child-when-sibling-changes.html`
- `css/selectors/invalidation/part-pseudo.html`
- `css/selectors/invalidation/sheet-going-away-002.html`
- `css/selectors/is-default-ns-001.html`
- `css/selectors/is-default-ns-002.html`
- `css/selectors/is-default-ns-003.html`
- `css/selectors/is-where-pseudo-elements.html`
- `css/selectors/is-where-visited.html`
- `css/selectors/not-default-ns-001.html`
- `css/selectors/not-default-ns-002.html`
- `css/selectors/not-default-ns-003.html`
- `css/selectors/not-links.html`
- `css/selectors/nth-child-and-nth-last-child.html`
- `css/selectors/nth-child-of-attribute.html`
- `css/selectors/nth-child-of-classname-002.html`
- `css/selectors/nth-child-of-classname.html`
- `css/selectors/nth-child-of-complex-selector-many-children-2.html`
- `css/selectors/nth-child-of-complex-selector-many-children.html`
- `css/selectors/nth-child-of-complex-selector.html`
- `css/selectors/nth-child-of-compound-selector.html`
- `css/selectors/nth-child-of-has.html`
- `css/selectors/nth-child-of-nesting.html`
- `css/selectors/nth-child-of-no-space-after-of.html`
- `css/selectors/nth-child-of-not.html`
- `css/selectors/nth-child-of-nth-child.html`
- `css/selectors/nth-child-of-pseudo.html`
- `css/selectors/nth-child-of-tagname.html`
- `css/selectors/nth-child-of-universal-selector.html`
- `css/selectors/nth-child-specificity-1.html`
- `css/selectors/nth-child-specificity-2.html`
- `css/selectors/nth-child-specificity-3.html`
- `css/selectors/nth-child-specificity-4.html`
- `css/selectors/nth-last-child-of-classname.html`
- `css/selectors/nth-last-child-of-complex-selector.html`
- `css/selectors/nth-last-child-of-compound-selector.html`
- `css/selectors/nth-last-child-of-nesting.html`
- `css/selectors/nth-last-child-of-no-space-after-of.html`
- `css/selectors/nth-last-child-of-style-sharing-1.html`
- `css/selectors/nth-last-child-of-style-sharing-2.html`
- `css/selectors/nth-last-child-of-tagname.html`
- `css/selectors/nth-last-child-specificity-1.html`
- `css/selectors/nth-last-child-specificity-2.html`
- `css/selectors/nth-last-child-specificity-3.html`
- `css/selectors/nth-last-child-specificity-4.html`
- `css/selectors/nth-of-invalid.html`
- `css/selectors/nth-of-selector-before.html`
- `css/selectors/of-type-selectors.xhtml`
- `css/selectors/old-tests/css3-modsel-101.xml`
- `css/selectors/old-tests/css3-modsel-101b.xml`
- `css/selectors/old-tests/css3-modsel-102.xml`
- `css/selectors/old-tests/css3-modsel-103.xml`
- `css/selectors/old-tests/css3-modsel-103b.xml`
- `css/selectors/old-tests/css3-modsel-105.xml`
- `css/selectors/old-tests/css3-modsel-105b.xml`
- `css/selectors/old-tests/css3-modsel-106.xml`
- `css/selectors/old-tests/css3-modsel-106b.xml`
- `css/selectors/old-tests/css3-modsel-108.xml`
- `css/selectors/old-tests/css3-modsel-108b.xml`
- `css/selectors/old-tests/css3-modsel-109.xml`
- `css/selectors/old-tests/css3-modsel-109b.xml`
- `css/selectors/old-tests/css3-modsel-110.xml`
- `css/selectors/old-tests/css3-modsel-110b.xml`
- `css/selectors/old-tests/css3-modsel-112.xml`
- `css/selectors/old-tests/css3-modsel-112b.xml`
- `css/selectors/old-tests/css3-modsel-115.xml`
- `css/selectors/old-tests/css3-modsel-115b.xml`
- `css/selectors/old-tests/css3-modsel-116.xml`
- `css/selectors/old-tests/css3-modsel-116b.xml`
- `css/selectors/old-tests/css3-modsel-117.xml`
- `css/selectors/old-tests/css3-modsel-117b.xml`
- `css/selectors/old-tests/css3-modsel-122.xml`
- `css/selectors/old-tests/css3-modsel-125.xml`
- `css/selectors/old-tests/css3-modsel-125b.xml`
- `css/selectors/old-tests/css3-modsel-126.xml`
- `css/selectors/old-tests/css3-modsel-126b.xml`
- `css/selectors/old-tests/css3-modsel-127.xml`
- `css/selectors/old-tests/css3-modsel-127b.xml`
- `css/selectors/old-tests/css3-modsel-128.xml`
- `css/selectors/old-tests/css3-modsel-128b.xml`
- `css/selectors/old-tests/css3-modsel-129.xml`
- `css/selectors/old-tests/css3-modsel-129b.xml`
- `css/selectors/old-tests/css3-modsel-134.xml`
- `css/selectors/old-tests/css3-modsel-134b.xml`
- `css/selectors/old-tests/css3-modsel-135.xml`
- `css/selectors/old-tests/css3-modsel-135b.xml`
- `css/selectors/old-tests/css3-modsel-136.xml`
- `css/selectors/old-tests/css3-modsel-136b.xml`
- `css/selectors/old-tests/css3-modsel-141.xml`
- `css/selectors/old-tests/css3-modsel-141b.xml`
- `css/selectors/old-tests/css3-modsel-142.xml`
- `css/selectors/old-tests/css3-modsel-142b.xml`
- `css/selectors/old-tests/css3-modsel-143.xml`
- `css/selectors/old-tests/css3-modsel-143b.xml`
- `css/selectors/old-tests/css3-modsel-148.xml`
- `css/selectors/old-tests/css3-modsel-149.xml`
- `css/selectors/old-tests/css3-modsel-149b.xml`
- `css/selectors/old-tests/css3-modsel-14b.xml`
- `css/selectors/old-tests/css3-modsel-151.xml`
- `css/selectors/old-tests/css3-modsel-152.xml`
- `css/selectors/old-tests/css3-modsel-154.xml`
- `css/selectors/old-tests/css3-modsel-155.xml`
- `css/selectors/old-tests/css3-modsel-155a.xml`
- `css/selectors/old-tests/css3-modsel-155b.xml`
- `css/selectors/old-tests/css3-modsel-155c.xml`
- `css/selectors/old-tests/css3-modsel-155d.xml`
- `css/selectors/old-tests/css3-modsel-156.xml`
- `css/selectors/old-tests/css3-modsel-156b.xml`
- `css/selectors/old-tests/css3-modsel-156c.xml`
- `css/selectors/old-tests/css3-modsel-157.xml`
- `css/selectors/old-tests/css3-modsel-158.xml`
- `css/selectors/old-tests/css3-modsel-15b.xml`
- `css/selectors/old-tests/css3-modsel-160.xml`
- `css/selectors/old-tests/css3-modsel-166.xml`
- `css/selectors/old-tests/css3-modsel-166a.xml`
- `css/selectors/old-tests/css3-modsel-167.xml`
- `css/selectors/old-tests/css3-modsel-167a.xml`
- `css/selectors/old-tests/css3-modsel-168.xml`
- `css/selectors/old-tests/css3-modsel-168a.xml`
- `css/selectors/old-tests/css3-modsel-169.xml`
- `css/selectors/old-tests/css3-modsel-169a.xml`
- `css/selectors/old-tests/css3-modsel-170.xml`
- `css/selectors/old-tests/css3-modsel-170a.xml`
- `css/selectors/old-tests/css3-modsel-170b.xml`
- `css/selectors/old-tests/css3-modsel-170c.xml`
- `css/selectors/old-tests/css3-modsel-170d.xml`
- `css/selectors/old-tests/css3-modsel-172a.xml`
- `css/selectors/old-tests/css3-modsel-172b.xml`
- `css/selectors/old-tests/css3-modsel-173a.xml`
- `css/selectors/old-tests/css3-modsel-173b.xml`
- `css/selectors/old-tests/css3-modsel-175a.xml`
- `css/selectors/old-tests/css3-modsel-175b.xml`
- `css/selectors/old-tests/css3-modsel-175c.xml`
- `css/selectors/old-tests/css3-modsel-176.xml`
- `css/selectors/old-tests/css3-modsel-177b.xml`
- `css/selectors/old-tests/css3-modsel-178.xml`
- `css/selectors/old-tests/css3-modsel-179.xml`
- `css/selectors/old-tests/css3-modsel-179a.xml`
- `css/selectors/old-tests/css3-modsel-180a.xml`
- `css/selectors/old-tests/css3-modsel-184a.xml`
- `css/selectors/old-tests/css3-modsel-184b.xml`
- `css/selectors/old-tests/css3-modsel-184c.xml`
- `css/selectors/old-tests/css3-modsel-184d.xml`
- `css/selectors/old-tests/css3-modsel-184e.xml`
- `css/selectors/old-tests/css3-modsel-184f.xml`
- `css/selectors/old-tests/css3-modsel-48.xml`
- `css/selectors/old-tests/css3-modsel-49.xml`
- `css/selectors/old-tests/css3-modsel-54.xml`
- `css/selectors/old-tests/css3-modsel-55.xml`
- `css/selectors/old-tests/css3-modsel-56.xml`
- `css/selectors/old-tests/css3-modsel-59.xml`
- `css/selectors/old-tests/css3-modsel-60.xml`
- `css/selectors/old-tests/css3-modsel-7b.xml`
- `css/selectors/old-tests/css3-modsel-83.xml`
- `css/selectors/old-tests/css3-modsel-87.xml`
- `css/selectors/old-tests/css3-modsel-87b.xml`
- `css/selectors/old-tests/css3-modsel-90.xml`
- `css/selectors/old-tests/css3-modsel-90b.xml`
- `css/selectors/old-tests/css3-modsel-99.xml`
- `css/selectors/old-tests/css3-modsel-99b.xml`
- `css/selectors/popover-open-with-has-sibling-selector.html`
- `css/selectors/remove-hovered-element.html`
- `css/selectors/root-siblings.html`
- `css/selectors/scope-without-scoping.html`
- `css/selectors/selection-image-001.html`
- `css/selectors/selection-image-002.html`
- `css/selectors/selector-placeholder-shown-type-change-001.html`
- `css/selectors/selector-placeholder-shown-type-change-002.html`
- `css/selectors/selector-placeholder-shown-type-change-003.html`
- `css/selectors/selector-read-write-type-change-001.html`
- `css/selectors/selector-read-write-type-change-002.html`
- `css/selectors/selector-required-type-change-001.html`
- `css/selectors/selector-required-type-change-002.html`
- `css/selectors/selector-required.html`
- `css/selectors/selector-structural-pseudo-root.html`
- `css/selectors/selectors-4/details-open-pseudo-001.html`
- `css/selectors/selectors-4/details-open-pseudo-002.html`
- `css/selectors/selectors-4/details-open-pseudo-003.html`
- `css/selectors/selectors-4/lang-000.html`
- `css/selectors/selectors-4/lang-001.html`
- `css/selectors/selectors-4/lang-002.html`
- `css/selectors/selectors-4/lang-003.html`
- `css/selectors/selectors-4/lang-004.html`
- `css/selectors/selectors-4/lang-005.html`
- `css/selectors/selectors-4/lang-006.html`
- `css/selectors/selectors-4/lang-007.html`
- `css/selectors/selectors-4/lang-008.html`
- `css/selectors/selectors-4/lang-009.html`
- `css/selectors/selectors-4/lang-010.html`
- `css/selectors/selectors-4/lang-011.html`
- `css/selectors/selectors-4/lang-012.html`
- `css/selectors/selectors-4/lang-013.html`
- `css/selectors/selectors-4/lang-014.html`
- `css/selectors/selectors-4/lang-015.html`
- `css/selectors/selectors-4/lang-016.html`
- `css/selectors/selectors-4/lang-017.html`
- `css/selectors/selectors-4/lang-018.html`
- `css/selectors/selectors-4/lang-019.html`
- `css/selectors/selectors-4/lang-020.html`
- `css/selectors/selectors-4/lang-021.html`
- `css/selectors/selectors-4/lang-022.html`
- `css/selectors/selectors-4/lang-023.html`
- `css/selectors/selectors-4/lang-024.html`
- `css/selectors/selectors-4/lang-025.html`
- `css/selectors/selectors-attr-many.html`
- `css/selectors/selectors-attr-white-space-001.html`
- `css/selectors/selectors-empty-001.xml`
- `css/selectors/selectors-namespace-001.xml`
- `css/selectors/sharing-in-svg-use.html`
- `css/selectors/text-emphasis-visited-inheritance.html`
- `css/selectors/text-fill-color-visited-inheritance.html`
- `css/selectors/text-stroke-color-visited-inheritance.html`
- `css/selectors/user-invalid-form-submission-invalidation.html`
- `css/selectors/visited-in-visited-compound.html`
- `css/selectors/visited-inheritance.html`
- `css/selectors/visited-nested.html`
- `css/selectors/xml-class-selector.xml`

### A script that acts as the user does (71 files)

- `css/selectors/active-after-relayouts.html`
- `css/selectors/active-display-none-001.html`
- `css/selectors/active-inside-link.html`
- `css/selectors/active-observable.html`
- `css/selectors/active-shadow-host.html`
- `css/selectors/active-toplayer-001.html`
- `css/selectors/focus-visible-001.html`
- `css/selectors/focus-visible-002.html`
- `css/selectors/focus-visible-003.html`
- `css/selectors/focus-visible-004.html`
- `css/selectors/focus-visible-005.html`
- `css/selectors/focus-visible-006.html`
- `css/selectors/focus-visible-007.html`
- `css/selectors/focus-visible-008.html`
- `css/selectors/focus-visible-011.html`
- `css/selectors/focus-visible-012.html`
- `css/selectors/focus-visible-013.html`
- `css/selectors/focus-visible-015.html`
- `css/selectors/focus-visible-016.html`
- `css/selectors/focus-visible-018-2.html`
- `css/selectors/focus-visible-018.html`
- `css/selectors/focus-visible-019.html`
- `css/selectors/focus-visible-021.html`
- `css/selectors/focus-visible-024.html`
- `css/selectors/focus-visible-025.html`
- `css/selectors/focus-visible-026.html`
- `css/selectors/focus-visible-027.html`
- `css/selectors/focus-visible-028.html`
- `css/selectors/focus-visible-script-focus-004.html`
- `css/selectors/focus-visible-script-focus-005.html`
- `css/selectors/focus-visible-script-focus-008-b.html`
- `css/selectors/focus-visible-script-focus-008.html`
- `css/selectors/focus-visible-script-focus-009.html`
- `css/selectors/focus-visible-script-focus-010.html`
- `css/selectors/focus-visible-script-focus-011.html`
- `css/selectors/focus-visible-script-focus-012.html`
- `css/selectors/focus-visible-script-focus-013.html`
- `css/selectors/focus-visible-script-focus-014.html`
- `css/selectors/focus-visible-script-focus-015.html`
- `css/selectors/focus-visible-script-focus-018.html`
- `css/selectors/focus-visible-script-focus-019.html`
- `css/selectors/focus-visible-script-focus-020.html`
- `css/selectors/has-focus-display-change.html`
- `css/selectors/hover-002.html`
- `css/selectors/hover-boundary-events.html`
- `css/selectors/hover-toplayer-001.html`
- `css/selectors/invalidation/fullscreen-pseudo-class-in-has.html`
- `css/selectors/invalidation/has-with-nesting-parent-containing-complex.html`
- `css/selectors/invalidation/has-with-nesting-parent-containing-hover.html`
- `css/selectors/invalidation/hover-active-pseudo-classes-when-ancestor-changes.html`
- `css/selectors/invalidation/link-pseudo-class-in-has.html`
- `css/selectors/invalidation/modal-pseudo-class-in-has.html`
- `css/selectors/invalidation/open-pseudo-class-in-has.html`
- `css/selectors/invalidation/user-action-pseudo-classes-in-has.html`
- `css/selectors/invalidation/user-valid-user-invalid.html`
- `css/selectors/modal-pseudo-class.html`
- `css/selectors/old-tests/css3-modsel-18.xml`
- `css/selectors/old-tests/css3-modsel-18a.xml`
- `css/selectors/old-tests/css3-modsel-18b.xml`
- `css/selectors/old-tests/css3-modsel-18c.xml`
- `css/selectors/old-tests/css3-modsel-19.xml`
- `css/selectors/old-tests/css3-modsel-19b.xml`
- `css/selectors/old-tests/css3-modsel-20.xml`
- `css/selectors/old-tests/css3-modsel-63.xml`
- `css/selectors/old-tests/css3-modsel-64.xml`
- `css/selectors/open-pseudo.html`
- `css/selectors/toplayer-transition-001.html`
- `css/selectors/user-action-pseudo-top-layer.html`
- `css/selectors/user-invalid.html`
- `css/selectors/user-valid.html`
- `css/selectors/valid-invalid-form-fieldset.html`

### A script that jsdom does not run (3 files)

- `css/selectors/invalidation/heading-pseudo-class-in-has-with-slot-reassignment.html`
- `css/selectors/invalidation/host-has-shadow-tree-element-at-nonsubject-position.html`
- `css/selectors/invalidation/host-has-shadow-tree-element-at-subject-position.html`

### A script that waits for what jsdom does not do (2 files)

- `css/selectors/invalidation/media-loading-pseudo-classes-in-has.sub.html`
- `css/selectors/invalidation/media-pseudo-classes-in-has.html`

### A script: it makes trees of 10,000 elements to find a browser that takes too long (1 file)

- `css/selectors/invalidation/has-complexity.html`

### A state: a sound or a film that plays (7 files)

- `css/selectors/media/media-loading-state-timing.sub.html`
- `css/selectors/media/media-loading-state.sub.html`
- `css/selectors/media/media-playback-state-timing.html`
- `css/selectors/media/media-playback-state.html`
- `css/selectors/media/media-playing-paused-style-invalidation.html`
- `css/selectors/media/sound-state-muted-attribute.html`
- `css/selectors/media/sound-state.html`

### A state: where the user points or types (25 files)

- `css/selectors/focus-display-none-001.html`
- `css/selectors/focus-in-focus-event-001.html`
- `css/selectors/focus-in-focusin-event-001.html`
- `css/selectors/focus-visible-009.html`
- `css/selectors/focus-visible-010.html`
- `css/selectors/focus-visible-014.html`
- `css/selectors/focus-visible-017-2.html`
- `css/selectors/focus-visible-017.html`
- `css/selectors/focus-visible-020.html`
- `css/selectors/focus-visible-023.html`
- `css/selectors/focus-visible-script-focus-001.html`
- `css/selectors/focus-within-001-ref.html`
- `css/selectors/focus-within-006-ref.html`
- `css/selectors/focus-within-007-ref.html`
- `css/selectors/focus-within-009.html`
- `css/selectors/focus-within-011-ref.html`
- `css/selectors/focus-within-012-ref.html`
- `css/selectors/focus-within-013-ref.html`
- `css/selectors/focus-within-display-none-001.html`
- `css/selectors/focus-within-focus-move.html`
- `css/selectors/focus-within-removal.html`
- `css/selectors/focus-within-shadow-001-ref.html`
- `css/selectors/focus-within-toplayer-001.html`
- `css/selectors/focus-within.html`
- `css/selectors/invalidation/focus-pseudo-classes-when-ancestor-changes.html`

### It judges only that the browser does not crash (25 files)

- `css/selectors/backdrop-input-crash.html`
- `css/selectors/chrome-40257746-crash.html`
- `css/selectors/crashtests/chrome-bug-565742178.html`
- `css/selectors/crashtests/chrome-bug-594481666.html`
- `css/selectors/crashtests/empty-pseudo-with-first-line.html`
- `css/selectors/crashtests/has-sibling-shadow-root-crash.html`
- `css/selectors/eof-right-after-selector-crash.html`
- `css/selectors/eof-some-after-selector-crash.html`
- `css/selectors/has-nth-of-crash.html`
- `css/selectors/has-sibling-chrome-crash.html`
- `css/selectors/invalidation/crashtests/has-pseudoclass-only-crash.html`
- `css/selectors/invalidation/crashtests/nth-child-of-attribute-crash.html`
- `css/selectors/invalidation/has-custom-state-crash.html`
- `css/selectors/invalidation/has-nested-pseudo-001-crash.html`
- `css/selectors/invalidation/has-nested-pseudo-002-crash.html`
- `css/selectors/invalidation/has-nested-pseudo-003-crash.html`
- `css/selectors/invalidation/input-in-range-disabled-crash.html`
- `css/selectors/invalidation/nth-of-namespace-class-invalidation-crash.html`
- `css/selectors/is-where-error-crash.html`
- `css/selectors/link-sharing-crash.html`
- `css/selectors/nth-child-of-whole-subtree-invalidation-crash.html`
- `css/selectors/nth-child-spurious-brace-crash.html`
- `css/selectors/pseudo-where-crash.html`
- `css/selectors/spurious-brace-crash.html`
- `css/selectors/visited-part-crash.html`

### No test: a part of another page, or what another page is compared with (164 files)

- `dom/nodes/ParentNode-querySelector-All-content.html`
- `dom/nodes/ParentNode-querySelector-All-content.xht`
- `dom/nodes/query-target-in-load-event.part.html`
- `css/selectors/attribute-selectors/attribute-case/resources/semantics-quirks.html`
- `css/selectors/attribute-selectors/attribute-case/resources/semantics-xml.xhtml`
- `css/selectors/attribute-selectors/attribute-case/resources/syntax-quirks.html`
- `css/selectors/attribute-selectors/attribute-case/resources/syntax-xml.xhtml`
- `css/selectors/caret-color-visited-inheritance-ref.html`
- `css/selectors/child-indexed-no-parent-ref.html`
- `css/selectors/dir-pseudo-update-document-element-ref.html`
- `css/selectors/dir-selector-change-001-ref.html`
- `css/selectors/dir-selector-change-003-ref.html`
- `css/selectors/dir-selector-change-004-ref.html`
- `css/selectors/dir-selector-white-space-001-ref.html`
- `css/selectors/dir-style-01-ref.html`
- `css/selectors/dir-style-02-ref.html`
- `css/selectors/dir-style-03-ref.html`
- `css/selectors/dir-style-04-ref.html`
- `css/selectors/first-letter-flag-001-ref.html`
- `css/selectors/first-line-bidi-001-ref.html`
- `css/selectors/first-line-bidi-002-ref.html`
- `css/selectors/floating-first-letter-ref.html`
- `css/selectors/has-display-none-checked-ref.html`
- `css/selectors/has-style-sharing-001-ref.html`
- `css/selectors/has-style-sharing-002-ref.html`
- `css/selectors/has-style-sharing-003-ref.html`
- `css/selectors/has-style-sharing-004-ref.html`
- `css/selectors/has-style-sharing-005-ref.html`
- `css/selectors/has-style-sharing-006-ref.html`
- `css/selectors/has-style-sharing-007-ref.html`
- `css/selectors/has-style-sharing-pseudo-001-ref.html`
- `css/selectors/has-style-sharing-pseudo-002-ref.html`
- `css/selectors/has-style-sharing-pseudo-003-ref.html`
- `css/selectors/has-style-sharing-pseudo-004-ref.html`
- `css/selectors/has-style-sharing-pseudo-005-ref.html`
- `css/selectors/has-style-sharing-pseudo-006-ref.html`
- `css/selectors/has-style-sharing-pseudo-007-ref.html`
- `css/selectors/has-style-sharing-pseudo-008-ref.html`
- `css/selectors/has-visited-ref.html`
- `css/selectors/i18n/lang-pseudo-class-across-shadow-boundaries-ref.html`
- `css/selectors/invalidation/any-link-attribute-removal-ref.html`
- `css/selectors/invalidation/class-id-attr-ref.html`
- `css/selectors/invalidation/negated-always-matches-negated-first-of-type-when-ancestor-changes-ref.html`
- `css/selectors/invalidation/negated-always-matches-negated-last-of-type-when-ancestor-changes-ref.html`
- `css/selectors/invalidation/negated-is-always-matches-negated-first-of-type-when-ancestor-changes-ref.html`
- `css/selectors/invalidation/negated-is-always-matches-negated-last-of-type-when-ancestor-changes-ref.html`
- `css/selectors/invalidation/negated-is-never-matches-negated-first-of-type-when-ancestor-changes-ref.html`
- `css/selectors/invalidation/negated-is-never-matches-negated-last-of-type-when-ancestor-changes-ref.html`
- `css/selectors/invalidation/negated-negated-first-of-type-when-ancestor-changes-ref.html`
- `css/selectors/invalidation/negated-negated-last-of-type-when-ancestor-changes-ref.html`
- `css/selectors/invalidation/negated-never-matches-negated-first-of-type-when-ancestor-changes-ref.html`
- `css/selectors/invalidation/negated-never-matches-negated-last-of-type-when-ancestor-changes-ref.html`
- `css/selectors/invalidation/negated-nth-child-when-ancestor-changes-ref.html`
- `css/selectors/invalidation/negated-nth-last-child-when-ancestor-changes-ref.html`
- `css/selectors/invalidation/nth-child-containing-ancestor-ref.html`
- `css/selectors/invalidation/nth-child-in-shadow-root-ref.html`
- `css/selectors/invalidation/nth-child-of-attr-largedom-ref.html`
- `css/selectors/invalidation/nth-child-of-attr-ref.html`
- `css/selectors/invalidation/nth-child-of-class-ref.html`
- `css/selectors/invalidation/nth-child-of-has-ref.html`
- `css/selectors/invalidation/nth-child-of-in-ancestor-ref.html`
- `css/selectors/invalidation/nth-child-of-in-shadow-root-ref.html`
- `css/selectors/invalidation/nth-child-of-pseudo-class-ref.html`
- `css/selectors/invalidation/nth-child-of-sibling-ref.html`
- `css/selectors/invalidation/nth-child-when-ancestor-changes-ref.html`
- `css/selectors/invalidation/nth-child-when-sibling-changes-ref.html`
- `css/selectors/invalidation/nth-last-child-in-shadow-root-ref.html`
- `css/selectors/invalidation/nth-last-child-of-attr-ref.html`
- `css/selectors/invalidation/nth-last-child-of-class-ref.html`
- `css/selectors/invalidation/nth-last-child-of-has-ref.html`
- `css/selectors/invalidation/nth-last-child-of-in-ancestor-ref.html`
- `css/selectors/invalidation/nth-last-child-of-in-shadow-root-ref.html`
- `css/selectors/invalidation/nth-last-child-of-pseudo-class-ref.html`
- `css/selectors/invalidation/nth-last-child-of-sibling-ref.html`
- `css/selectors/invalidation/nth-last-child-when-ancestor-changes-ref.html`
- `css/selectors/invalidation/nth-last-child-when-sibling-changes-ref.html`
- `css/selectors/invalidation/part-pseudo-ref.html`
- `css/selectors/invalidation/sheet-going-away-002-ref.html`
- `css/selectors/is-where-pseudo-elements-ref.html`
- `css/selectors/is-where-visited-ref.html`
- `css/selectors/not-links-ref.html`
- `css/selectors/nth-child-and-nth-last-child-ref.html`
- `css/selectors/nth-child-of-classname-ref.html`
- `css/selectors/nth-child-of-complex-selector-many-children-2-ref.html`
- `css/selectors/nth-child-of-complex-selector-many-children-ref.html`
- `css/selectors/nth-child-of-complex-selector-ref.html`
- `css/selectors/nth-child-of-compound-selector-ref.html`
- `css/selectors/nth-child-of-nesting-ref.html`
- `css/selectors/nth-child-of-no-space-after-of-ref.html`
- `css/selectors/nth-child-of-pseudo-ref.html`
- `css/selectors/nth-child-of-tagname-ref.html`
- `css/selectors/nth-child-specificity-1-ref.html`
- `css/selectors/nth-child-specificity-2-ref.html`
- `css/selectors/nth-child-specificity-3-ref.html`
- `css/selectors/nth-child-specificity-4-ref.html`
- `css/selectors/nth-last-child-of-classname-ref.html`
- `css/selectors/nth-last-child-of-complex-selector-ref.html`
- `css/selectors/nth-last-child-of-compound-selector-ref.html`
- `css/selectors/nth-last-child-of-style-sharing-1-ref.html`
- `css/selectors/nth-last-child-of-style-sharing-2-ref.html`
- `css/selectors/nth-last-child-of-tagname-ref.html`
- `css/selectors/nth-last-child-specificity-1-ref.html`
- `css/selectors/nth-last-child-specificity-2-ref.html`
- `css/selectors/nth-last-child-specificity-3-ref.html`
- `css/selectors/nth-last-child-specificity-4-ref.html`
- `css/selectors/of-type-selectors-ref.xhtml`
- `css/selectors/old-tests/css3-modsel-16.xml`
- `css/selectors/old-tests/css3-modsel-17.xml`
- `css/selectors/old-tests/css3-modsel-184-ref.xht`
- `css/selectors/old-tests/css3-modsel-27a.xml`
- `css/selectors/old-tests/css3-modsel-61.xml`
- `css/selectors/old-tests/css3-modsel-62.xml`
- `css/selectors/old-tests/css3-modsel-83-ref.xml`
- `css/selectors/old-tests/reference/bq-u-u-u-green.xht`
- `css/selectors/old-tests/reference/br-this-line-green-color.xht`
- `css/selectors/old-tests/reference/br4em-this-line-green-color.xht`
- `css/selectors/old-tests/reference/first-letter-lime-background.xht`
- `css/selectors/old-tests/reference/first-line-lime-background.xht`
- `css/selectors/old-tests/reference/lime-bg-paras-g-u-g-g-u.xht`
- `css/selectors/old-tests/reference/lime-bg-paras-g-u-g-u-u.xht`
- `css/selectors/old-tests/reference/lime-bg-paras-g-u-g-u.xht`
- `css/selectors/old-tests/reference/lime-bg-paras-g-u-u-g-g.xht`
- `css/selectors/old-tests/reference/lime-bg-paras-u-g-g-u-u-g.xht`
- `css/selectors/old-tests/reference/lime-bg-paras-u-g-u-g-g.xht`
- `css/selectors/old-tests/reference/seven-green-divs.xht`
- `css/selectors/old-tests/reference/this-address-p-p-p-lime-background.xht`
- `css/selectors/old-tests/reference/this-line-green-background.xht`
- `css/selectors/old-tests/reference/this-line-green-color.xht`
- `css/selectors/old-tests/reference/this-line-lime-background-offset.xht`
- `css/selectors/old-tests/reference/this-line-lime-background.xht`
- `css/selectors/old-tests/reference/this-test-has-passed-desc.xht`
- `css/selectors/old-tests/reference/three-p-lime-background-except-middle.xht`
- `css/selectors/old-tests/reference/three-paragraph-lime-characters.xht`
- `css/selectors/remove-hovered-element-ref.html`
- `css/selectors/resources/partitioned-visited-cross-site-iframe.html`
- `css/selectors/resources/partitioned-visited-same-site-iframe.html`
- `css/selectors/selection-image-001-no-selection-noref.html`
- `css/selectors/selection-image-001-noref.html`
- `css/selectors/selector-placeholder-shown-type-change-001-ref.html`
- `css/selectors/selector-placeholder-shown-type-change-002-ref.html`
- `css/selectors/selector-placeholder-shown-type-change-003-ref.html`
- `css/selectors/selector-read-write-type-change-001-ref.html`
- `css/selectors/selector-read-write-type-change-002-ref.html`
- `css/selectors/selector-required-ref.html`
- `css/selectors/selector-required-type-change-001-ref.html`
- `css/selectors/selector-required-type-change-002-ref.html`
- `css/selectors/selector-structural-pseudo-root-ref.html`
- `css/selectors/selectors-4/details-open-pseudo-001-ref.html`
- `css/selectors/selectors-4/details-open-pseudo-003-ref.html`
- `css/selectors/selectors-4/lang-000-ref.html`
- `css/selectors/selectors-4/lang-020-ref.html`
- `css/selectors/selectors-attr-many-ref.html`
- `css/selectors/selectors-attr-white-space-001-ref.html`
- `css/selectors/selectors-empty-001-ref.xml`
- `css/selectors/selectors-namespace-001-ref.xml`
- `css/selectors/sharing-in-svg-use-ref.html`
- `css/selectors/text-emphasis-visited-inheritance-ref.html`
- `css/selectors/text-fill-color-visited-inheritance-ref.html`
- `css/selectors/text-stroke-color-visited-inheritance-ref.html`
- `css/selectors/user-invalid-form-submission-invalidation-ref.html`
- `css/selectors/visited-in-visited-compound-ref.html`
- `css/selectors/visited-inheritance-ref.html`
- `css/selectors/visited-nested-ref.html`
- `css/selectors/xml-class-selector-ref.xml`

### Tentative: no standard says it yet (22 files)

- `css/selectors/class-prefix-selector-has-invalidation.tentative.html`
- `css/selectors/class-prefix-selector-has-matching.tentative.html`
- `css/selectors/class-prefix-selector-invalidation-quirks.tentative.html`
- `css/selectors/class-prefix-selector-invalidation.tentative.html`
- `css/selectors/class-prefix-selector-matching-quirks.tentative.html`
- `css/selectors/class-prefix-selector-matching.tentative.html`
- `css/selectors/class-prefix-selector-prefix-boundary-invalidation.tentative.html`
- `css/selectors/class-prefix-selector-pseudo-class-invalidation.tentative.html`
- `css/selectors/class-prefix-selector-queryselector.tentative.html`
- `css/selectors/class-prefix-selector-shadow-dom-invalidation.tentative.html`
- `css/selectors/focus-visible-022.tentative.html`
- `css/selectors/focus-visible-script-focus-002.tentative.html`
- `css/selectors/focus-visible-script-focus-003.tentative.html`
- `css/selectors/focus-visible-script-focus-006.tentative.html`
- `css/selectors/focus-visible-script-focus-007.tentative.html`
- `css/selectors/focus-visible-script-focus-016.tentative.html`
- `css/selectors/focus-visible-script-focus-017.tentative.html`
- `css/selectors/partitioned-visited-manual.tentative.html`
- `css/selectors/user-valid-user-invalid-multifield-inputs.tentative.html`
- `css/selectors/parsing/parse-class-prefix.tentative.html`
- `css/selectors/parsing/parse-has-class-prefix.tentative.html`
- `css/selectors/parsing/parse-has-slotted.tentative.html`

## Cases

The other cases of these files are in the data, except where the title says that there is none. A line has the name of the test, and the selector when only one of its questions is left out.

### dom/nodes/Element-matches.html

- `In-document Element.matches: :target pseudo-class selector, matching the element referenced by the URL fragment identifier (with no refNodes): :target`, `:target`: a state that a script or the address of the page sets
- `Document should not support matches`: it asks only whether there is such a method, or gives it no text
- `Detached Element supports matches`: it asks only whether there is such a method, or gives it no text
- `Fragment should not support matches`: it asks only whether there is such a method, or gives it no text
- `In-document Element supports matches`: it asks only whether there is such a method, or gives it no text
- `DIV Element.matches no parameter`: it asks only whether there is such a method, or gives it no text
- `NULL Element.matches no parameter`: it asks only whether there is such a method, or gives it no text
- `UNDEFINED Element.matches no parameter`: it asks only whether there is such a method, or gives it no text
- `In-document Element.matches: :link and :visited pseudo-class selectors, matching no elements (with no refNodes): #head :link, #head :visited`: no selector decides it: it passes even when any one answer is changed
- `In-document Element.matches: :link and :visited pseudo-class selectors, matching no elements (with refNode Element): :link, #head :visited`: no selector decides it: it passes even when any one answer is changed

### dom/nodes/Element-webkitMatchesSelector.html

- `In-document Element.webkitMatchesSelector: :target pseudo-class selector, matching the element referenced by the URL fragment identifier (with no refNodes): :ta…`, `:target`: a state that a script or the address of the page sets
- `Document should not support webkitMatchesSelector`: it asks only whether there is such a method, or gives it no text
- `Detached Element supports webkitMatchesSelector`: it asks only whether there is such a method, or gives it no text
- `Fragment should not support webkitMatchesSelector`: it asks only whether there is such a method, or gives it no text
- `In-document Element supports webkitMatchesSelector`: it asks only whether there is such a method, or gives it no text
- `DIV Element.webkitMatchesSelector no parameter`: it asks only whether there is such a method, or gives it no text
- `NULL Element.webkitMatchesSelector no parameter`: it asks only whether there is such a method, or gives it no text
- `UNDEFINED Element.webkitMatchesSelector no parameter`: it asks only whether there is such a method, or gives it no text
- `In-document Element.webkitMatchesSelector: :link and :visited pseudo-class selectors, matching no elements (with no refNodes): #head :link, #head :visited`: no selector decides it: it passes even when any one answer is changed
- `In-document Element.webkitMatchesSelector: :link and :visited pseudo-class selectors, matching no elements (with refNode Element): :link, #head :visited`: no selector decides it: it passes even when any one answer is changed

### dom/nodes/ParentNode-querySelector-All-xht.xht

- `Document.querySelectorAll: Attribute presence selector, not matching title attribute, case sensitivity: #attr-presence [*|TiTlE]`, `#attr-presence [*|TiTlE]`: the rules of XML for names
- `Document.querySelector: Attribute presence selector, not matching title attribute, case sensitivity: #attr-presence [*|TiTlE]`, `#attr-presence [*|TiTlE]`: the rules of XML for names
- `Document.querySelectorAll: :target pseudo-class selector, matching the element referenced by the URL fragment identifier: :target`, `:target`: a state that a script or the address of the page sets
- `Document.querySelector: :target pseudo-class selector, matching the element referenced by the URL fragment identifier: :target`, `:target`: a state that a script or the address of the page sets
- `Detached Element.querySelectorAll: Attribute presence selector, not matching title attribute, case sensitivity: #attr-presence [*|TiTlE]`, `#attr-presence [*|TiTlE]`: the rules of XML for names
- `Detached Element.querySelector: Attribute presence selector, not matching title attribute, case sensitivity: #attr-presence [*|TiTlE]`, `#attr-presence [*|TiTlE]`: the rules of XML for names
- `Fragment.querySelectorAll: Attribute presence selector, not matching title attribute, case sensitivity: #attr-presence [*|TiTlE]`, `#attr-presence [*|TiTlE]`: the rules of XML for names
- `Fragment.querySelector: Attribute presence selector, not matching title attribute, case sensitivity: #attr-presence [*|TiTlE]`, `#attr-presence [*|TiTlE]`: the rules of XML for names
- `In-document Element.querySelectorAll: Attribute presence selector, not matching title attribute, case sensitivity: #attr-presence [*|TiTlE]`, `#attr-presence [*|TiTlE]`: the rules of XML for names
- `In-document Element.querySelector: Attribute presence selector, not matching title attribute, case sensitivity: #attr-presence [*|TiTlE]`, `#attr-presence [*|TiTlE]`: the rules of XML for names
- `In-document Element.querySelectorAll: :target pseudo-class selector, matching the element referenced by the URL fragment identifier: :target`, `:target`: a state that a script or the address of the page sets
- `In-document Element.querySelector: :target pseudo-class selector, matching the element referenced by the URL fragment identifier: :target`, `:target`: a state that a script or the address of the page sets
- `Document supports querySelector`: it asks only whether there is such a method, or gives it no text
- `Document supports querySelectorAll`: it asks only whether there is such a method, or gives it no text
- `Detached Element supports querySelector`: it asks only whether there is such a method, or gives it no text
- `Detached Element supports querySelectorAll`: it asks only whether there is such a method, or gives it no text
- `Fragment supports querySelector`: it asks only whether there is such a method, or gives it no text
- `Fragment supports querySelectorAll`: it asks only whether there is such a method, or gives it no text
- `In-document Element supports querySelector`: it asks only whether there is such a method, or gives it no text
- `In-document Element supports querySelectorAll`: it asks only whether there is such a method, or gives it no text
- `Document.querySelectorAll no parameter`: it asks only whether there is such a method, or gives it no text
- `Document.querySelector no parameter`: it asks only whether there is such a method, or gives it no text
- `Detached Element.querySelectorAll no parameter`: it asks only whether there is such a method, or gives it no text
- `Detached Element.querySelector no parameter`: it asks only whether there is such a method, or gives it no text
- `Fragment.querySelectorAll no parameter`: it asks only whether there is such a method, or gives it no text
- `Fragment.querySelector no parameter`: it asks only whether there is such a method, or gives it no text
- `In-document Element.querySelectorAll no parameter`: it asks only whether there is such a method, or gives it no text
- `In-document Element.querySelector no parameter`: it asks only whether there is such a method, or gives it no text

### dom/nodes/ParentNode-querySelector-All.html

- `Document.querySelectorAll: :target pseudo-class selector, matching the element referenced by the URL fragment identifier: :target`, `:target`: a state that a script or the address of the page sets
- `Document.querySelector: :target pseudo-class selector, matching the element referenced by the URL fragment identifier: :target`, `:target`: a state that a script or the address of the page sets
- `In-document Element.querySelectorAll: :target pseudo-class selector, matching the element referenced by the URL fragment identifier: :target`, `:target`: a state that a script or the address of the page sets
- `In-document Element.querySelector: :target pseudo-class selector, matching the element referenced by the URL fragment identifier: :target`, `:target`: a state that a script or the address of the page sets
- `Document supports querySelector`: it asks only whether there is such a method, or gives it no text
- `Document supports querySelectorAll`: it asks only whether there is such a method, or gives it no text
- `Detached Element supports querySelector`: it asks only whether there is such a method, or gives it no text
- `Detached Element supports querySelectorAll`: it asks only whether there is such a method, or gives it no text
- `Fragment supports querySelector`: it asks only whether there is such a method, or gives it no text
- `Fragment supports querySelectorAll`: it asks only whether there is such a method, or gives it no text
- `In-document Element supports querySelector`: it asks only whether there is such a method, or gives it no text
- `In-document Element supports querySelectorAll`: it asks only whether there is such a method, or gives it no text
- `Document.querySelectorAll no parameter`: it asks only whether there is such a method, or gives it no text
- `Document.querySelector no parameter`: it asks only whether there is such a method, or gives it no text
- `Detached Element.querySelectorAll no parameter`: it asks only whether there is such a method, or gives it no text
- `Detached Element.querySelector no parameter`: it asks only whether there is such a method, or gives it no text
- `Fragment.querySelectorAll no parameter`: it asks only whether there is such a method, or gives it no text
- `Fragment.querySelector no parameter`: it asks only whether there is such a method, or gives it no text
- `In-document Element.querySelectorAll no parameter`: it asks only whether there is such a method, or gives it no text
- `In-document Element.querySelector no parameter`: it asks only whether there is such a method, or gives it no text

### dom/nodes/ParentNode-querySelector-escapes.html

- `"\ud83dsurrogateFirst" should never match with "#\\d83d surrogateFirst"`, `#\d83d surrogateFirst`: half of a pair of surrogates: no text of Pharo can have it
- `"surrogateSecond\udd11" should never match with "#surrogateSecond\\dd11"`, `#surrogateSecond\dd11`: half of a pair of surrogates: no text of Pharo can have it

### dom/nodes/ParentNode-querySelector-host-pseudo-class.html

- `Using :host pseudo-class selector in shadow DOM`, `:host > article`: a shadow tree

### dom/nodes/query-target-in-load-event.html

- `(before the tests)`, `:target`: a state that a script or the address of the page sets

### css/selectors/attribute-selectors/attribute-case/cssom.html

- `[foo="bar"] /* sanity check */ insertRule in @media`: the same question as without @media, which is in the data
- `[foo="bar"] /* sanity check */ getting CSSRule#cssText in @media`: the same question as without @media, which is in the data
- `[foo="bar"] /* sanity check */ getting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[foo="bar"] /* sanity check */ setting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[foo="bar" i] insertRule in @media`: the same question as without @media, which is in the data
- `[foo="bar" i] getting CSSRule#cssText in @media`: the same question as without @media, which is in the data
- `[foo="bar" i] getting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[foo="bar" i] setting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[foo="bar" /**/ i] insertRule in @media`: the same question as without @media, which is in the data
- `[foo="bar" /**/ i] getting CSSRule#cssText in @media`: the same question as without @media, which is in the data
- `[foo="bar" /**/ i] getting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[foo="bar" /**/ i] setting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[foo="bar"/**/i] insertRule in @media`: the same question as without @media, which is in the data
- `[foo="bar"/**/i] getting CSSRule#cssText in @media`: the same question as without @media, which is in the data
- `[foo="bar"/**/i] getting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[foo="bar"/**/i] setting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[*|foo="bar" i] insertRule in @media`: the same question as without @media, which is in the data
- `[*|foo="bar" i] getting CSSRule#cssText in @media`: the same question as without @media, which is in the data
- `[*|foo="bar" i] getting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[*|foo="bar" i] setting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[foo="bar" s] insertRule in @media`: the same question as without @media, which is in the data
- `[foo="bar" s] getting CSSRule#cssText in @media`: the same question as without @media, which is in the data
- `[foo="bar" s] getting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[foo="bar" s] setting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[foo="bar" /**/ s] insertRule in @media`: the same question as without @media, which is in the data
- `[foo="bar" /**/ s] getting CSSRule#cssText in @media`: the same question as without @media, which is in the data
- `[foo="bar" /**/ s] getting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[foo="bar" /**/ s] setting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[foo="bar"/**/s] insertRule in @media`: the same question as without @media, which is in the data
- `[foo="bar"/**/s] getting CSSRule#cssText in @media`: the same question as without @media, which is in the data
- `[foo="bar"/**/s] getting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[foo="bar"/**/s] setting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[*|foo="bar" s] insertRule in @media`: the same question as without @media, which is in the data
- `[*|foo="bar" s] getting CSSRule#cssText in @media`: the same question as without @media, which is in the data
- `[*|foo="bar" s] getting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[*|foo="bar" s] setting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[class~="bar"] insertRule in @media`: the same question as without @media, which is in the data
- `[class~="bar"] getting CSSRule#cssText in @media`: the same question as without @media, which is in the data
- `[class~="bar"] getting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[class~="bar"] setting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[class~="bar" i] insertRule in @media`: the same question as without @media, which is in the data
- `[class~="bar" i] getting CSSRule#cssText in @media`: the same question as without @media, which is in the data
- `[class~="bar" i] getting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[class~="bar" i] setting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[class~="bar" s] insertRule in @media`: the same question as without @media, which is in the data
- `[class~="bar" s] getting CSSRule#cssText in @media`: the same question as without @media, which is in the data
- `[class~="bar" s] getting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data
- `[class~="bar" s] setting CSSStyleRule#selectorText in @media`: the same question as without @media, which is in the data

### css/selectors/attribute-selectors/attribute-case/syntax.html

- `[foo='bar' i {}] in standards mode`: the brace ends the selector: it is about the style sheet around it
- `[foo='bar' {} i] in standards mode`: the brace ends the selector: it is about the style sheet around it
- `[foo='bar' {i}] in standards mode`: the brace ends the selector: it is about the style sheet around it
- `[foo='bar' i {}] in quirks mode`: the brace ends the selector: it is about the style sheet around it
- `[foo='bar' {} i] in quirks mode`: the brace ends the selector: it is about the style sheet around it
- `[foo='bar' {i}] in quirks mode`: the brace ends the selector: it is about the style sheet around it
- `[foo='bar' i {}] in XML`: the brace ends the selector: it is about the style sheet around it
- `[foo='bar' {} i] in XML`: the brace ends the selector: it is about the style sheet around it
- `[foo='bar' {i}] in XML`: the brace ends the selector: it is about the style sheet around it

### css/selectors/attribute-selectors/attribute-case/xhtml-mixed-case-attribute-ancestor.xhtml

- `[fooBar] descendant combinator matches mixed-case attribute on HTML element`, `[fooBar] .descendant`: the rules of XML for names
- `[dataItem] child combinator matches mixed-case attribute on HTML element`, `[dataItem] > .child`: the rules of XML for names
- `[fooBar] matches through an intermediate ancestor`, `[fooBar] .descendant`: the rules of XML for names

### css/selectors/dir-pseudo-on-input-element.html

- `input element whose type attribute is in the telephone state`, `:dir(ltr)`: a state that a script or the address of the page sets
- `input element whose type attribute is in the telephone state`, `:dir(rtl)`: a state that a script or the address of the page sets
- `input element whose type attribute is in the password state`, `:dir(ltr)`: a state that a script or the address of the page sets
- `input element whose type attribute is in the password state`, `:dir(rtl)`: a state that a script or the address of the page sets
- `input element whose type attribute is in the text state`, `:dir(ltr)`: a state that a script or the address of the page sets
- `input element whose type attribute is in the text state`, `:dir(rtl)`: a state that a script or the address of the page sets
- `input element whose type attribute is in the search state`, `:dir(ltr)`: a state that a script or the address of the page sets
- `input element whose type attribute is in the search state`, `:dir(rtl)`: a state that a script or the address of the page sets
- `input element whose type attribute is in the url state`, `:dir(ltr)`: a state that a script or the address of the page sets
- `input element whose type attribute is in the url state`, `:dir(rtl)`: a state that a script or the address of the page sets
- `input element whose type attribute is in the email state`, `:dir(ltr)`: a state that a script or the address of the page sets
- `input element whose type attribute is in the email state`, `:dir(rtl)`: a state that a script or the address of the page sets
- `dynamic changes to type of input elements affect whether value is used for dir=auto`, `:dir(ltr)`: a state that a script or the address of the page sets
- `dynamic changes to type of input elements affect whether value is used for dir=auto`, `:dir(rtl)`: a state that a script or the address of the page sets

### css/selectors/featureless-006.html

- `* does not match the shadow host`, `*`: a shadow tree
- `div does not match the shadow host`, `div`: a shadow tree
- `.host does not match the shadow host`, `.host`: a shadow tree
- `:nth-of-type(1) does not match the shadow host`, `:nth-of-type(1)`: a shadow tree
- `:host matches the shadow host`, `:host`: a shadow tree
- `:host(.host) matches the shadow host`, `:host(.host)`: a shadow tree
- `:not(:host) does not match the shadow host`, `:not(:host)`: a shadow tree
- `:not(:not(:host)) matches the shadow host`, `:not(:not(:host))`: a shadow tree
- `:not(:not(:not(:host))) does not match the shadow host`, `:not(:not(:not(:host)))`: a shadow tree
- `:is(:not(:not(:host))) matches the shadow host`, `:is(:not(:not(:host)))`: a shadow tree
- `:where(:host) matches the shadow host`, `:where(:host)`: a shadow tree
- `:not(span) does not match the shadow host`, `:not(span)`: a shadow tree
- `:not(.foo) does not match the shadow host`, `:not(.foo)`: a shadow tree
- `:not(:nth-of-type(99)) does not match the shadow host`, `:not(:nth-of-type(99))`: a shadow tree
- `:not(:hover) does not match the shadow host`, `:not(:hover)`: a shadow tree
- `:not(:host.host) does not match the shadow host`, `:not(:host.host)`: a shadow tree
- `:not(.foo:host) does not match the shadow host`, `:not(.foo:host)`: a shadow tree
- `:not(:host > .foo) does not match the shadow host`, `:not(:host > .foo)`: a shadow tree
- `:not(:host(.host)) does not match the shadow host`, `:not(:host(.host))`: a shadow tree
- `:host:has(.inner) matches the shadow host`, `:host:has(.inner)`: a shadow tree
- `:not(:has(.inner)) does not match the shadow host`, `:not(:has(.inner))`: a shadow tree
- `:not(:host:has(.inner)) does not match the shadow host`, `:not(:host:has(.inner))`: a shadow tree
- `:not(:has(.inner):host) does not match the shadow host`, `:not(:has(.inner):host)`: a shadow tree
- `:not(:host(.nope)) does not match the shadow host after a class change`, `:not(:host(.nope))`: a shadow tree
- `:not(:host(#nope)) does not match the shadow host after an id change`, `:not(:host(#nope))`: a shadow tree
- `:not(:host([a])) does not match the shadow host after an attribute change`, `:not(:host([a]))`: a shadow tree
- `:host(.nope) matches the shadow host after a class change`, `:host(.nope)`: a shadow tree
- `[a]:host does not match the shadow host`: no selector decides it: it passes even when any one answer is changed
- `[a^='']:host does not match the shadow host`: no selector decides it: it passes even when any one answer is changed
- `::before does not match the shadow host`: a pseudo-element: it is no element, so no search answers it
- `:host::before matches the shadow host`: a pseudo-element: it is no element, so no search answers it
- `:is(:host)::before matches the shadow host`: a pseudo-element: it is no element, so no search answers it
- `:not(:not(:host))::before matches the shadow host`: a pseudo-element: it is no element, so no search answers it
- `:not(:hover)::before does not match the shadow host`: a pseudo-element: it is no element, so no search answers it

### css/selectors/featureless-007.html

- `:host matches the shadow host with no namespace`, `:host`: a shadow tree
- `:host:host matches the shadow host with no namespace`, `:host:host`: a shadow tree
- `:host matches the shadow host with a foreign default namespace`, `:host`: a shadow tree
- `:host:host matches the shadow host with a foreign default namespace`, `:host:host`: a shadow tree
- `:host matches the shadow host with a default namespace the host is in`, `:host`: a shadow tree
- `:host:host matches the shadow host with a default namespace the host is in`, `:host:host`: a shadow tree
- `:host matches the shadow host with a foreign prefixed namespace`, `:host`: a shadow tree
- `:host:host matches the shadow host with a foreign prefixed namespace`, `:host:host`: a shadow tree
- `:is(:host) matches the shadow host with no namespace`, `:is(:host)`: a shadow tree
- `:is(:host) matches the shadow host with a foreign prefixed namespace`, `:is(:host)`: a shadow tree
- `:where(:host) matches the shadow host with no namespace`, `:where(:host)`: a shadow tree
- `:where(:host) matches the shadow host with a foreign prefixed namespace`, `:where(:host)`: a shadow tree
- `:not(:not(:host)) matches the shadow host with no namespace`, `:not(:not(:host))`: a shadow tree
- `:not(:not(:host)) matches the shadow host with a foreign prefixed namespace`, `:not(:not(:host))`: a shadow tree
- `:host(.host) matches the shadow host with no namespace`, `:host(.host)`: a shadow tree
- `:host(.host) matches the shadow host with a default namespace the host is in`, `:host(.host)`: a shadow tree
- `:host(.host) matches the shadow host with a foreign prefixed namespace`, `:host(.host)`: a shadow tree

### css/selectors/hash-collision-cssom.html (no case is left)

- `Test string hash collision in bucketing`: a style sheet that a script adds

### css/selectors/invalidation/attribute-or-elemental-selectors-in-has.html

- `initial_color: div#div_child.color`: no selector decides it: it passes even when any one answer is changed
- `initial_color: div#div_grandchild.color`: no selector decides it: it passes even when any one answer is changed

### css/selectors/invalidation/child-indexed-pseudo-classes-in-has.html

- `Prepend #div3.orange: #nth_child_3n`: no selector decides it: it passes even when any one answer is changed

### css/selectors/invalidation/defined-in-has.html (no case is left)

- `Test :has() invalidation with :defined pseudo-class`: a script: it says which elements are defined, or gives them a state of its own

### css/selectors/invalidation/defined.html (no case is left)

- `:defined selector is effective`: a script: it says which elements are defined, or gives them a state of its own

### css/selectors/invalidation/has-css-nesting-shared.html (no case is left)

- `add .test to trigger1 - check subject1_1`: a style sheet with rules inside of rules
- `add .test to trigger1 - check subject1_2`: a style sheet with rules inside of rules
- `remove .test from trigger1 - check subject1_1`: a style sheet with rules inside of rules
- `remove .test from trigger1 - check subject1_2`: a style sheet with rules inside of rules
- `add .test to trigger2 - check subject2_1`: a style sheet with rules inside of rules
- `add .test to trigger2 - check subject2_2`: a style sheet with rules inside of rules
- `remove .test from trigger2 - check subject2_1`: a style sheet with rules inside of rules
- `remove .test from trigger2 - check subject2_2`: a style sheet with rules inside of rules
- `add .test to trigger3 - check subject3_1`: a style sheet with rules inside of rules
- `add .test to trigger3 - check subject3_2`: a style sheet with rules inside of rules
- `remove .test from trigger3 - check subject3_1`: a style sheet with rules inside of rules
- `remove .test from trigger3 - check subject3_2`: a style sheet with rules inside of rules

### css/selectors/invalidation/has-pseudo-element-subject-child-mutation.html (no case is left)

- `Initially 5px`: no selector decides it: it passes even when any one answer is changed
- `Pseudo-element ::before invalidates when a matching child is added (attribute selector, child combinator)`: a pseudo-element: it is no element, so no search answers it
- `Pseudo-element ::before invalidates when a matching child is added (class selector, child combinator)`: a pseudo-element: it is no element, so no search answers it
- `Pseudo-element ::before invalidates when a matching descendant is added (class selector, descendant combinator)`: a pseudo-element: it is no element, so no search answers it

### css/selectors/invalidation/has-with-pseudo-class.html

- `Set checked on checkbox, testing subject`, `main:has(#checkbox:checked) > #subject`: a state that a script or the address of the page sets
- `Set select on option`, `main:has(#option:checked) > #subject`: a state that a script or the address of the page sets
- `Set value of text_input, testing subject`, `main:has(#text_input:valid) > #subject`: a state that a script or the address of the page sets
- `Set value of text_input, testing subject2`, `main:not(:has(#text_input:invalid)) > #subject2`: a state that a script or the address of the page sets
- `Set value of text_input, testing subject3`, `main:has(#form:valid) > #subject3`: a state that a script or the address of the page sets
- `Set value of text_input, testing subject4`, `main:not(:has(#form:invalid)) > #subject4`: a state that a script or the address of the page sets
- `Before set disabled on checkbox, testing subject`: no selector decides it: it passes even when any one answer is changed

### css/selectors/invalidation/host-context-pseudo-class-in-has.html

- `After adding 'a' to #host_parent: Check #subject1 color`, `.subject:has(:is(:host-context(.a) > .foo .bar))`: a shadow tree
- `After adding 'a' to #host_parent: Check #subject2 color`, `.subject:has(:is(:host-context(.a) .bar))`: a shadow tree

### css/selectors/invalidation/host-pseudo-class-in-has.html

- `After adding 'a' to #host: Check #subject1 color`, `.subject:has(:is(:host(.a) > .foo .bar))`: a shadow tree
- `After adding 'a' to #host: Check #subject2 color`, `.subject:has(:is(:host(.a) .bar))`: a shadow tree

### css/selectors/invalidation/input-pseudo-classes-in-has.html

- `:checked & :indeterminate invalidation on <input>`, `.ancestor:has(#checkme:checked)`: a state that a script or the address of the page sets
- `:checked & :indeterminate invalidation on <input>`, `.ancestor:has(#checkme:indeterminate)`: a state that a script or the address of the page sets
- `:valid invalidation`, `.ancestor:has(#textinput:valid)`: a state that a script or the address of the page sets
- `:out-of-range invalidation`, `.ancestor:has(#numberinput:out-of-range)`: a state that a script or the address of the page sets

### css/selectors/invalidation/is-pseudo-containing-complex-in-has.html

- `[ .red:has(#descendant:is(.a_has_scope .b)) ] #has_scope.classList.remove('red') : check #has_scope color`: no selector decides it: it passes even when any one answer is changed
- `[ .green:has(#descendant:is(.p + .c_has_scope ~ .d .e)) ] #has_scope.classList.remove('green') : check #has_scope color`: no selector decides it: it passes even when any one answer is changed
- `[ .blue:has(~ #indirect_next:is(.p + .f_has_scope ~ .g)) ] #has_scope.classList.remove('blue') : check #has_scope color`: no selector decides it: it passes even when any one answer is changed
- `[ .yellow:has(~ #indirect_next:is(.h_has_scope .i)) ] #has_scope.classList.remove('yellow') : check #has_scope color`: no selector decides it: it passes even when any one answer is changed
- `[ .purple:has(~ #indirect_next:is(.p + .j_has_scope ~ .k .l)) ] #has_scope.classList.remove('purple') : check #has_scope color`: no selector decides it: it passes even when any one answer is changed
- `[ .orange:has(#descendant:is(:is(.m, .n) .o)) ] #has_scope.classList.remove('orange') : check #has_scope color`: no selector decides it: it passes even when any one answer is changed

### css/selectors/invalidation/is-where-pseudo-containing-hard-pseudo-and-never-matching.html

- `subject1 color after focus is red`, `#subject1:is(.container:has(.descendant):focus-within, .never-matches)`: a state that a script or the address of the page sets
- `subject2 color after focus is orangered`, `#subject2:where(.container:has(.descendant):focus-within, .never-matches)`: a state that a script or the address of the page sets
- `subject3 color after focus is darkred`, `#subject3:is(:nth-child(1 of .container):focus-within, .never-matches)`: a state that a script or the address of the page sets
- `subject4 color after focus is pink`, `#subject4:where(:nth-child(1 of .container):focus-within, .never-matches)`: a state that a script or the address of the page sets

### css/selectors/invalidation/not-pseudo-containing-complex-in-has.html

- `[ .red:has(#descendant:not(.a_has_scope .b)) ] #has_scope.classList.remove('red') : check #has_scope color`: no selector decides it: it passes even when any one answer is changed
- `[ .green:has(#descendant:not(.p + .c_has_scope ~ .d .e)) ] #has_scope.classList.remove('green') : check #has_scope color`: no selector decides it: it passes even when any one answer is changed
- `[ .blue:has(~ #indirect_next:not(.p + .f_has_scope ~ .g)) ] #has_scope.classList.remove('blue') : check #has_scope color`: no selector decides it: it passes even when any one answer is changed
- `[ .yellow:has(~ #indirect_next:not(.h_has_scope .i)) ] #has_scope.classList.remove('yellow') : check #has_scope color`: no selector decides it: it passes even when any one answer is changed
- `[ .purple:has(~ #indirect_next:not(.p + .j_has_scope ~ .k .l)) ] #has_scope.classList.remove('purple') : check #has_scope color`: no selector decides it: it passes even when any one answer is changed
- `[ .orange:has(#descendant:not(.m:not(.n) .o)) ] #has_scope.classList.remove('orange') : check #has_scope color`: no selector decides it: it passes even when any one answer is changed

### css/selectors/invalidation/nth-child-of-checked.html

- `:nth-child(2 of :checked) after checking an earlier sibling`, `.nth-child > :nth-child(2 of :checked), .nth-last-child > :nth-last-child(2 of :checked)`: a state that a script or the address of the page sets
- `:nth-child(2 of :checked) after unchecking an earlier sibling`, `.nth-child > :nth-child(2 of :checked), .nth-last-child > :nth-last-child(2 of :checked)`: a state that a script or the address of the page sets
- `:nth-last-child(2 of :checked) after checking a later sibling`, `.nth-child > :nth-child(2 of :checked), .nth-last-child > :nth-last-child(2 of :checked)`: a state that a script or the address of the page sets
- `:nth-last-child(2 of :checked) after unchecking a later sibling`, `.nth-child > :nth-child(2 of :checked), .nth-last-child > :nth-last-child(2 of :checked)`: a state that a script or the address of the page sets

### css/selectors/invalidation/state-in-has.html (no case is left)

- `Test :has() invalidation with :state() pseudo-classes`: a script: it says which elements are defined, or gives them a state of its own

### css/selectors/invalidation/subject-has-invalidation-with-display-none-anchor-element.html

- `CSS Selectors Invalidation: subject :has() invalidation with display: none anchor element`, `#target:has(~ input:checked)`: a state that a script or the address of the page sets

### css/selectors/invalidation/target-pseudo-in-has.html

- `CSS Selectors Invalidation: :target pseudo-class in :has() argument`, `:target`: a state that a script or the address of the page sets
- `CSS Selectors Invalidation: :target pseudo-class in :has() argument`, `#parent1:has(:target)`: a state that a script or the address of the page sets
- `CSS Selectors Invalidation: :target pseudo-class in :has() argument`, `#parent2:has(:target)`: a state that a script or the address of the page sets
- `CSS Selectors Invalidation: :target pseudo-class in :has() argument`, `#parent3:not(:has(:target))`: a state that a script or the address of the page sets

### css/selectors/is-where-shadow.html

- `:is() inside :host()`, `:host(:is(.a, .b)) b`: a shadow tree
- `:is() inside :host-context()`, `:host-context(:is(.parent1, .parent2)) i`: a shadow tree

### css/selectors/old-tests/css3-modsel-159.xml (no case is left)

- `Syntax and parsing of new pseudo-elements`: a pseudo-element: it is no element, so no search answers it

### css/selectors/old-tests/css3-modsel-181.xml

- `Case sensitivity of selectors in XML`, `.cs P`: the rules of XML for names
- `Case sensitivity of selectors in XML`, `.cs .span2 SPAN`: the rules of XML for names

### css/selectors/old-tests/css3-modsel-21.xml

- `CSS3 :target pseudo-class`, `p:target`: a state that a script or the address of the page sets

### css/selectors/old-tests/css3-modsel-3.xml (no case is left)

- `Universal selector matches expected elements`: no selector decides it: it passes even when any one answer is changed

### css/selectors/old-tests/css3-modsel-38.xml (no case is left)

- `::first-line background-color should be lime`: a pseudo-element: it is no element, so no search answers it

### css/selectors/old-tests/css3-modsel-39.xml (no case is left)

- `::first-letter pseudo-element background-color should be lime`: a pseudo-element: it is no element, so no search answers it

### css/selectors/old-tests/css3-modsel-39a.xml (no case is left)

- `::first-letter on ::before content should be lime`: a pseudo-element: it is no element, so no search answers it

### css/selectors/old-tests/css3-modsel-39b.xml (no case is left)

- `::first-letter pseudo-element background-color should be lime`: a pseudo-element: it is no element, so no search answers it

### css/selectors/old-tests/css3-modsel-39c.xml (no case is left)

- `::first-letter pseudo-element with ::before pseudo-element`: a pseudo-element: it is no element, so no search answers it

### css/selectors/old-tests/css3-modsel-3a.xml (no case is left)

- `Universal selector matches elements`: no selector decides it: it passes even when any one answer is changed

### css/selectors/old-tests/css3-modsel-41.xml (no case is left)

- `::before pseudo-element background-color`: a pseudo-element: it is no element, so no search answers it

### css/selectors/old-tests/css3-modsel-41a.xml (no case is left)

- `p::before has green background`: a pseudo-element: it is no element, so no search answers it

### css/selectors/old-tests/css3-modsel-42.xml (no case is left)

- `::after pseudo-element background-color should be lime`: a pseudo-element: it is no element, so no search answers it

### css/selectors/old-tests/css3-modsel-42a.xml (no case is left)

- `p:after pseudo-element`: a pseudo-element: it is no element, so no search answers it

### css/selectors/old-tests/css3-modsel-65.xml

- `NEGATED :focus pseudo-class`, `a:not(:focus)`: a state that a script or the address of the page sets

### css/selectors/old-tests/css3-modsel-66.xml

- `NEGATED :target pseudo-class`, `p:not(:target)`: a state that a script or the address of the page sets

### css/selectors/selector-placeholder-shown-emptify-placeholder.html

- `input:placeholder-shown should not be matched`, `:placeholder-shown`: a state that a script or the address of the page sets
- `textarea:placeholder-shown should not be matched`, `:placeholder-shown`: a state that a script or the address of the page sets

### css/selectors/valid-invalid-pseudo.html

- `Does not fire event when querying invalid input`, `input:invalid`: a state that a script or the address of the page sets
- `Does not fire event when querying invalid form`, `form:invalid`: a state that a script or the address of the page sets

### css/selectors/webkit-pseudo-element.html

- `webkit-prefixed pseudo-element selectors should be accessible from CSSOM`: a pseudo-element: it is no element, so no search answers it
