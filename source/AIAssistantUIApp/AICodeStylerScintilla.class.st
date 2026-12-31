Class {
	#name : 'AICodeStylerScintilla',
	#superclass : 'AICodeStyler',
	#instVars : [
		'styleAttributesMap',
		'colors'
	],
	#category : 'AIAssistantUIApp'
}

{ #category : 'Instantiation' }
AICodeStylerScintilla class >> new [

	| defaultStyleDefinition styleAttributesMap |

	(StsPowerTools scStyleDefinitionFor: 'BackgroundColor' secondary: 'ForegroundColor') backColor = Color white ifFalse: [
		^ AICodeStyler new ].
	defaultStyleDefinition := StsPowerTools scStyleDefinitionFor: 'ForegroundColor'.
	(defaultStyleDefinition isBold not and: [ defaultStyleDefinition italics not ]) ifFalse: [
		^ AICodeStyler new ].
	styleAttributesMap := AIScintillaSmalltalkExpressionStyler styleMap collect: [ :mappingID |
		| styleDefinition color |
		styleDefinition := StsPowerTools scStyleDefinitionFor: mappingID secondary: 'ForegroundColor'.
		styleDefinition underlined not & styleDefinition eolfilled not
			& (styleDefinition isSpecified: styleDefinition sdFont) not & (styleDefinition isSpecified: styleDefinition sdSize) not
			& ((styleDefinition isSpecified: styleDefinition sdBack) & (styleDefinition backColor ~= Color white)) not ifFalse: [
				^ AICodeStyler new ].
		color := ((styleDefinition isSpecified: styleDefinition sdFore) ifTrue: [ styleDefinition ] ifFalse: [ defaultStyleDefinition ]) foreColor.
		AICodeStylingAttributes color: color isBold: styleDefinition isBold isItalic: styleDefinition italics ].
	^ self styleAttributesMap: styleAttributesMap
]

{ #category : 'Instantiation' }
AICodeStylerScintilla class >> styleAttributesMap: styleAttributesMap [

	^ self basicNew initializeWithStyleAttributesMap: styleAttributesMap
]

{ #category : 'Accessing' }
AICodeStylerScintilla >> colors [

	^ colors
]

{ #category : 'Initialization' }
AICodeStylerScintilla >> initializeWithStyleAttributesMap: initialStyleAttributesMap [

	super initialize.
	styleAttributesMap := initialStyleAttributesMap.
	colors := Array withAll: (Set withAll: ((styleAttributesMap values collect: [ :attributes | attributes color ]) reject: [ :color | color isNil ])).
]

{ #category : 'Accessing' }
AICodeStylerScintilla >> styleAttributesMap [

	^ styleAttributesMap
]

{ #category : 'Private',
  #vaVisibility : 'private' }
AICodeStylerScintilla >> stylingTextElementsFromEditor: editor [

	| elements index defaultAttributes |

	elements := OrderedCollection new.
	index := 0.
	defaultAttributes := styleAttributesMap at: VastScintillaLexerConstants::SCE_VAST_DEFAULT.
	[ index < editor getTextLength ] whileTrue: [
		| start currentAttributes string |
		start := index.
		currentAttributes := styleAttributesMap at: (editor getStyleAt: index) ifAbsent: [ defaultAttributes ].
		index := index + 1.
		[ index < editor getTextLength and: [ (styleAttributesMap at: (editor getStyleAt: index) ifAbsent: [ defaultAttributes ]) = currentAttributes ] ]
			whileTrue: [ index := index + 1 ].
		[ index < editor getTextLength and: [ ((editor getCharAt: index) bitAnd: 2r11000000) = 2r10000000 ] ]
			whileTrue: [ index := index + 1 ].
		string := (UnicodeString utf8: (editor getTextRange: start with: index)) asReducedString.
		elements add: (currentAttributes textElementWithString: string) ].
	^ elements
]

{ #category : 'Styling' }
AICodeStylerScintilla >> textElementForCodeBlock: textBlock [

	| editor |

	textBlock codeAssistProvider contentType = #smalltalk ifFalse: [
		^ super textElementForCodeBlock: textBlock ].
	(editor := AICodeStylingScintillaEditor new)
		setText: textBlock code.
	(AIScintillaSmalltalkExpressionStyler newForContentAssistant: (AICodeStylingContentAssistant on: editor))
		styleNeededFrom: 0 to: editor getTextLength.
	^ AIChatTextElementSequence elements: (self stylingTextElementsFromEditor: editor)
]
