Class {
	#name : 'AICodeStylingScintillaEditor',
	#superclass : 'Object',
	#instVars : [
		'contents',
		'styles',
		'stylingPosition',
		'lineStarts'
	],
	#category : 'AIAssistantUIApp'
}

{ #category : 'ScEd-API-text' }
AICodeStylingScintillaEditor >> getCharAt: pos [

	^ (self getCharacterAt: pos) asInteger
]

{ #category : 'ScEd-API-text' }
AICodeStylingScintillaEditor >> getCharacterAt: pos [

	^ contents at: pos + 1 ifAbsent: [ Character value: 0 ]
]

{ #category : 'ScEd-API-text' }
AICodeStylingScintillaEditor >> getLine: line [

	| startPosition endPosition |

	startPosition := self lineStarts at: line + 1 ifAbsent: [ ^ '' ].
	endPosition := self lineStarts at: line + 2 ifAbsent: [ self getTextLength ].
	^ self getTextRange: startPosition with: endPosition
]

{ #category : 'ScEd-API-info' }
AICodeStylingScintillaEditor >> getLineCount [

	^ self lineStarts size
]

{ #category : 'ScEd-API-info' }
AICodeStylingScintillaEditor >> getLineLength: line [

	^ (self getLine: line) size
]

{ #category : 'ScEd-API-style' }
AICodeStylingScintillaEditor >> getStyleAt: pos [

	^ styles at: pos + 1 ifAbsent: [ 0 ]
]

{ #category : 'CW-API' }
AICodeStylingScintillaEditor >> getSubstring: start numChars: numChars [

	| result |

	(start < 0 or: [ numChars < 0 ]) ifTrue: [ ^ nil ].
	start > self getTextLength ifTrue: [ ^ nil ].
	numChars = 0 ifTrue: [ ^ '' ].
	result := self getTextRange: start with: ((start + numChars) min: self getTextLength).
	result isEmpty ifTrue: [ ^ nil ].
	^ result
]

{ #category : 'ScEd-API-text' }
AICodeStylingScintillaEditor >> getTextLength [

	^ contents size
]

{ #category : 'ScEd-API-text' }
AICodeStylingScintillaEditor >> getTextRange: startPos with: endPos [

	| firstIndex lastIndex |

	(startPos < 0 or: [ endPos > self getTextLength ]) ifTrue: [ ^ '' ].
	firstIndex := startPos + 1.
	lastIndex := endPos = -1 ifTrue: [ self getTextLength ] ifFalse: [ endPos ].
	firstIndex > lastIndex ifTrue: [ ^ '' ].
	^ contents copyFrom: firstIndex to: lastIndex
]

{ #category : 'ScEd-API-info' }
AICodeStylingScintillaEditor >> lineFromPosition: pos [

	| lowIndex highIndex |

	pos <= 0 ifTrue: [ ^ 0 ].
	lowIndex := 1.
	highIndex := self lineStarts size.
	[ lowIndex <= highIndex ] whileTrue: [
		| middleIndex |
		middleIndex := (lowIndex + highIndex) // 2.
		(self lineStarts at: middleIndex) <= pos
			ifTrue: [ lowIndex := middleIndex + 1 ]
			ifFalse: [ highIndex := middleIndex - 1 ] ].
	^ highIndex - 1
]

{ #category : 'Private',
  #vaVisibility : 'private' }
AICodeStylingScintillaEditor >> lineStarts [

	^ lineStarts ifNil: [
		lineStarts := OrderedCollection with: 0.
		0 to: self getTextLength - 1 do: [ :position |
			| character |
			character := self getCharacterAt: position.
			(character = Character lf or: [
				character = Character cr and: [ (self getCharacterAt: position + 1) ~= Character lf ] ])
					ifTrue: [ lineStarts add: position + 1 ] ].
		lineStarts ]
]

{ #category : 'ScEd-API-style' }
AICodeStylingScintillaEditor >> setStyling: length style: style [

	| endPosition |

	length < 1 ifTrue: [ ^ self ].
	endPosition := (stylingPosition + length) min: self getTextLength.
	stylingPosition to: endPosition - 1 do: [ :position |
		styles at: position + 1 put: style ].
	stylingPosition := endPosition.
]

{ #category : 'ScEd-API-text' }
AICodeStylingScintillaEditor >> setText: text [

	contents := text asUtf8Bytes asString.
	styles := ByteArray new: contents size.
	stylingPosition := 0.
	lineStarts := nil.
]

{ #category : 'ScEd-API-style' }
AICodeStylingScintillaEditor >> startStyling: pos mask: unused [

	stylingPosition := pos max: 0
]
