"
A button must have a name. A button for sending or resetting a form has one from the browser.

```smalltalk
(HTML5Parser parse: '<button title=Close></button>') accessibilityFaults ""#()""
```
"
Class {
	#name : 'HTML5ButtonNameRule',
	#superclass : 'HTML5NameRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5ButtonNameRule class >> criteria [

	^ #( '4.1.2' )
]

{ #category : 'accessing' }
HTML5ButtonNameRule class >> id [

	^ '97a4e1'
]

{ #category : 'accessing' }
HTML5ButtonNameRule class >> title [

	^ 'Button has non-empty accessible name'
]

{ #category : 'private' }
HTML5ButtonNameRule >> advice [
	^ 'Write a text in the button. When it shows only a picture, give the picture a text, or the button the attribute aria-label.'
]

{ #category : 'checking' }
HTML5ButtonNameRule >> appliesTo: anAccessibleElement [
	"Another rule is for the buttons that are pictures."

	^ anAccessibleElement role = 'button' and: [ anAccessibleElement isIncluded and: [ anAccessibleElement isImageButton not ] ]
]
