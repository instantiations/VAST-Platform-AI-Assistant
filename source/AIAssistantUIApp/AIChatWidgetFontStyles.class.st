Class {
	#name : 'AIChatWidgetFontStyles',
	#superclass : 'Object',
	#instVars : [
		'normal',
		'bold',
		'italic',
		'boldItalic'
	],
	#category : 'AIAssistantUIApp'
}

{ #category : 'Not categorized' }
AIChatWidgetFontStyles class >> normal: normal bold: bold italic: italic boldItalic: boldItalic [

	^ self basicNew initializeWithNormal: normal bold: bold italic: italic boldItalic: boldItalic
]

{ #category : 'Not categorized' }
AIChatWidgetFontStyles class >> size: fontSize monospaced: useMonospacedFonts [

	| fontNameTemplate fontFamily additionalInfo fontSpacing fontStructs |

	fontNameTemplate := '-misc-%1-%2-%3-semicondensed-%4-*-%5-*-*-%6-*-iso8859-1'.
	fontFamily := useMonospacedFonts ifTrue: [ 'fixed' ] ifFalse: [ 'fixed' ].
	additionalInfo := useMonospacedFonts ifTrue: [ '' ] ifFalse: [ '' ].
	fontSpacing := useMonospacedFonts ifTrue: [ 'c' ] ifFalse: [ 'c' ].
	fontStructs := #('medium' 'bold') collect: [ :fontWeight | #('r' 'o') collect: [ :fontSlant |
		CgDisplay default loadQueryFont: (fontNameTemplate bindWith: fontFamily with: fontWeight with: (fontWeight = 'bold' ifTrue: [ 'r' ] ifFalse: [ fontSlant ]) with: additionalInfo with: fontSize with: fontSpacing) ] ].
	^ self normal: fontStructs first first bold: fontStructs second first italic: fontStructs first second boldItalic: fontStructs second second
]

{ #category : 'Not categorized' }
AIChatWidgetFontStyles >> bold [

	^ bold
]

{ #category : 'Not categorized' }
AIChatWidgetFontStyles >> boldItalic [

	^ boldItalic
]

{ #category : 'Not categorized' }
AIChatWidgetFontStyles >> freeFonts [

	normal freeFont.
	bold freeFont.
	italic freeFont.
	boldItalic freeFont.
]

{ #category : 'Not categorized' }
AIChatWidgetFontStyles >> initializeWithNormal: initialNormal bold: initialBold italic: initialItalic boldItalic: initialBoldItalic [

	self initialize.
	normal := initialNormal.
	bold := initialBold.
	italic := initialItalic.
	boldItalic := initialBoldItalic.
]

{ #category : 'Not categorized' }
AIChatWidgetFontStyles >> italic [

	^ italic
]

{ #category : 'Not categorized' }
AIChatWidgetFontStyles >> normal [

	^ normal
]
