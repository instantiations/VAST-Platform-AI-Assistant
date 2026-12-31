Class {
	#name : 'AICodeStylerScintillaTest',
	#superclass : 'TestCase',
	#category : 'AIAssistantTestsApp'
}

{ #category : 'Asserting' }
AICodeStylerScintillaTest >> assertTextElementForCodeBlock: code infoString: infoString equals: expectedTextElement [

	self assertTextElementForCodeBlock: code infoString: infoString styleAttributesMap: self defaultThemeStyleAttributesMap equals: expectedTextElement
]

{ #category : 'Asserting' }
AICodeStylerScintillaTest >> assertTextElementForCodeBlock: code infoString: infoString styleAttributesMap: styleAttributesMap equals: expectedTextElement [

	self assert: ((AICodeStylerScintilla styleAttributesMap: styleAttributesMap) textElementForCodeBlock: (AIChatTextBlockCode code: code infoString: infoString))
		equals: expectedTextElement
]

{ #category : 'Asserting' }
AICodeStylerScintillaTest >> assertTextElementForSmalltalkCodeBlock: code hasElements: elements [

	self assertTextElementForSmalltalkCodeBlock: code styleAttributesMap: self defaultThemeStyleAttributesMap hasElements: elements
]

{ #category : 'Asserting' }
AICodeStylerScintillaTest >> assertTextElementForSmalltalkCodeBlock: code styleAttributesMap: styleAttributesMap hasElements: elements [

	self assertTextElementForCodeBlock: code infoString: 'smalltalk' styleAttributesMap: styleAttributesMap
		equals: (AIChatTextElementSequence elements: (OrderedCollection withAll: elements))
]

{ #category : 'Private',
  #vaVisibility : 'private' }
AICodeStylerScintillaTest >> defaultThemeStyleAttributesMap [

	| defaultAttributes attributesByMappingID |

	defaultAttributes := AICodeStylingAttributes color: Color black isBold: false isItalic: false.
	attributesByMappingID := LookupTable new
		at: 'Self' put: (AICodeStylingAttributes color: Color darkMagenta isBold: true isItalic: false);
		at: 'Return' put: (AICodeStylingAttributes color: Color black isBold: true isItalic: false);
		at: 'TrueFalseNil' put: (AICodeStylingAttributes color: Color darkMagenta isBold: true isItalic: false);
		at: 'NumberLiteral' put: (AICodeStylingAttributes color: Color darkRed isBold: false isItalic: false);
		at: 'StringLiteral' put: (AICodeStylingAttributes color: Color darkRed isBold: false isItalic: false);
		at: 'SymbolLiteral' put: (AICodeStylingAttributes color: Color darkRed isBold: false isItalic: false);
		at: 'Comment' put: (AICodeStylingAttributes color: Color darkGreen isBold: false isItalic: true);
		at: 'Global' put: (AICodeStylingAttributes color: Color blue isBold: false isItalic: false);
		yourself.
	^ AIScintillaSmalltalkExpressionStyler styleMap collect: [ :mappingID |
		attributesByMappingID at: mappingID ifAbsent: [ defaultAttributes ] ]
]

{ #category : 'Running' }
AICodeStylerScintillaTest >> selectorsToSkip [

	^ super selectorsToSkip , ((StsPowerTools currentEditorTheme = 'Default' and: [ (StsPowerTools editorThemes includesKey: 'Default') not ])
		ifTrue: [ #() ] ifFalse: [ #(#testNew) ])
]

{ #category : 'Testing' }
AICodeStylerScintillaTest >> testNew [

	self assert: (Set withAll: AICodeStylerScintilla new styleAttributesMap associations)
		equals: (Set withAll: self defaultThemeStyleAttributesMap associations)
]

{ #category : 'Testing' }
AICodeStylerScintillaTest >> testTextElementForCodeBlock [

	self assertTextElementForCodeBlock: '' infoString: nil
		equals: (AIChatTextElementString string: '').
	self assertTextElementForCodeBlock: '1 + 2' infoString: nil
		equals: (AIChatTextElementString string: '1 + 2').
	self assertTextElementForCodeBlock: '1 + 2' infoString: 'text'
		equals: (AIChatTextElementString string: '1 + 2').

	self assertTextElementForSmalltalkCodeBlock: '' hasElements: #().
	self assertTextElementForSmalltalkCodeBlock: '1 + 2' hasElements: {
		AIChatTextElementColor color: Color darkRed element: (AIChatTextElementString string: '1').
		AIChatTextElementColor color: Color black element: (AIChatTextElementString string: ' + ').
		AIChatTextElementColor color: Color darkRed element: (AIChatTextElementString string: '2') }.
	self assertTextElementForSmalltalkCodeBlock: '[ :x | ]' hasElements: {
		AIChatTextElementColor color: Color black element: (AIChatTextElementString string: '[ :x | ]') }.
	self assertTextElementForSmalltalkCodeBlock: 'Object class' hasElements: {
		AIChatTextElementColor color: Color blue element: (AIChatTextElementString string: 'Object').
		AIChatTextElementColor color: Color black element: (AIChatTextElementString string: ' class') }.
	self assertTextElementForSmalltalkCodeBlock: 'CldtConstants::LineDelimiter' hasElements: {
		AIChatTextElementColor color: Color black element: (AIChatTextElementString string: 'CldtConstants::').
		AIChatTextElementColor color: Color blue element: (AIChatTextElementString string: 'LineDelimiter') }.
	self assertTextElementForSmalltalkCodeBlock: (UnicodeString escaped: '"\u{B1}"') hasElements: {
		AIChatTextElementEmphasis isStrong: false element: (AIChatTextElementColor color: Color darkGreen element: (AIChatTextElementString string: (UnicodeString escaped: '"\u{B1}"'))) }.
	self assertTextElementForSmalltalkCodeBlock: (UnicodeString escaped: '$\u{B1}') hasElements: {
		AIChatTextElementColor color: Color black element: (AIChatTextElementString string: (UnicodeString escaped: '$\u{B1}')) }.
	self assertTextElementForSmalltalkCodeBlock: (UnicodeString escaped: '''\u{B1}''') hasElements: {
		AIChatTextElementColor color: Color darkRed element: (AIChatTextElementString string: (UnicodeString escaped: '''\u{B1}''')) }.
	self assertTextElementForSmalltalkCodeBlock: (UnicodeString escaped: '"\u{1F600}"') hasElements: {
		AIChatTextElementEmphasis isStrong: false element: (AIChatTextElementColor color: Color darkGreen element: (AIChatTextElementString string: (UnicodeString escaped: '"\u{1F600}"'))) }.
	self assertTextElementForSmalltalkCodeBlock: (UnicodeString escaped: '$\u{1F600}') hasElements: {
		AIChatTextElementColor color: Color black element: (AIChatTextElementString string: (UnicodeString escaped: '$\u{1F600}')) }.
	self assertTextElementForSmalltalkCodeBlock: (UnicodeString escaped: '''\u{1F600}''') hasElements: {
		AIChatTextElementColor color: Color darkRed element: (AIChatTextElementString string: (UnicodeString escaped: '''\u{1F600}''')) }.

	self assertTextElementForSmalltalkCodeBlock: (UnicodeString escaped: '$\u{1F600}')
		styleAttributesMap: (self defaultThemeStyleAttributesMap copy
			at: VastScintillaLexerConstants::SCE_VAST_CHARACTER put: (AICodeStylingAttributes color: Color darkRed isBold: false isItalic: false);
			yourself)
		hasElements: {
			AIChatTextElementColor color: Color darkRed element: (AIChatTextElementString string: (UnicodeString escaped: '$\u{1F600}')) }.

	self assertTextElementForSmalltalkCodeBlock:
			'| stream |' , String crlf ,
			'stream := WriteStream on: String new.' , String lf ,
			'#(''olleh'' ''dlrow'')' , String crlf ,
			(String with: Character tab) , 'do: [ :word | stream nextPutAll: word reverse ]' , String lf ,
			(String with: Character tab) , 'separatedBy: [ stream space ].' , String lf ,
			'^ stream contents'
		hasElements: {
			AIChatTextElementColor color: Color black element: (AIChatTextElementString string:
				'| stream |' , String crlf ,
				'stream := ').
			AIChatTextElementColor color: Color blue element: (AIChatTextElementString string: 'WriteStream').
			AIChatTextElementColor color: Color black element: (AIChatTextElementString string: ' on: ').
			AIChatTextElementColor color: Color blue element: (AIChatTextElementString string: 'String').
			AIChatTextElementColor color: Color black element: (AIChatTextElementString string:
				' new.' , String lf ,
				'#(''olleh'' ''dlrow'')' , String crlf ,
				(String with: Character tab) , 'do: [ :word | stream nextPutAll: word reverse ]' , String lf ,
				(String with: Character tab) , 'separatedBy: [ stream space ].' , String lf).
			AIChatTextElementEmphasis isStrong: true element: (AIChatTextElementColor color: Color black element: (AIChatTextElementString string: '^')).
			AIChatTextElementColor color: Color black element: (AIChatTextElementString string: ' stream contents') }.
]
