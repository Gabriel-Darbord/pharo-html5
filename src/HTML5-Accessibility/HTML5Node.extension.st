Extension { #name : 'HTML5Node' }

{ #category : '*HTML5-Accessibility' }
HTML5Node >> accessibilityFaults [
	"Answer an HTML5AccessibilityResult for each fault that I find. A page without faults is not proven to be accessible."

	^ self accessibilityReport faults
]

{ #category : '*HTML5-Accessibility' }
HTML5Node >> accessibilityReport [
	"Look for accessibility faults with all rules. See HTML5AccessibilityCheck for other ways to do it."

	^ HTML5AccessibilityCheck new check: self
]
