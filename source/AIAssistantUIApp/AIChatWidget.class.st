Class {
	#name : 'AIChatWidget',
	#superclass : 'CwExtendedPrimitive',
	#instVars : [
		'chat',
		'scrollBar',
		'scrollBarValueFactor',
		'drawingArea',
		'drawnInteractableAreas',
		'pointedToInteractableArea',
		'selecting',
		'selectionScrollTimeoutID',
		'selectionStartPoint',
		'selectionEndPoint',
		'selectedString',
		'scrollBarNextMinMaxValue',
		'scrollBarMinMaxValue'
	],
	#classVars : [
		'BaseFontSize',
		'BaseFontSetPerScale',
		'HeadingFontSetsPerScale'
	],
	#category : 'AIAssistantUIApp'
}

{ #category : 'Not categorized' }
AIChatWidget class >> baseFontSetAtScale: scale [

	^ (BaseFontSetPerScale ifNil: [ BaseFontSetPerScale := Dictionary new ])
		at: scale ifAbsentPut: [ AIChatWidgetFontSet size: (self baseFontSize * scale) floor ]
]

{ #category : 'Not categorized' }
AIChatWidget class >> baseFontSize [

	^ BaseFontSize ifNil: [ 100 ]
]

{ #category : 'Not categorized' }
AIChatWidget class >> baseFontSize: newSize [

	CwAppContext default asyncExecInUI: [
		BaseFontSize := newSize.
		self resetFontSets.
		self allInstances do: [ :widget |
			widget isRealized ifTrue: [
				widget resetTextSegmentLayout ] ] ]
]

{ #category : 'Not categorized' }
AIChatWidget class >> headingFontSetsAtScale: scale [

	^ (HeadingFontSetsPerScale ifNil: [ HeadingFontSetsPerScale := Dictionary new ])
		at: scale ifAbsentPut: [ #(150 125 110 100) collect: [ :factor | AIChatWidgetFontSet size: (self baseFontSize * (factor / 100) * scale) floor ] ]
]

{ #category : 'Not categorized' }
AIChatWidget class >> resetFontSets [

	BaseFontSetPerScale ifNotNil: [
		BaseFontSetPerScale do: [ :fontSet | fontSet freeFonts ].
		BaseFontSetPerScale := nil ].
	HeadingFontSetsPerScale ifNotNil: [
		HeadingFontSetsPerScale do: [ :headingFontSets | headingFontSets do: [ :headingFontSet | headingFontSet freeFonts ] ].
		HeadingFontSetsPerScale := nil ].
]

{ #category : 'Not categorized' }
AIChatWidget >> addSelectionScrollTimeout [

	selectionScrollTimeoutID := CwAppContext default addTimeout: 25 receiver: self selector: #selectionScrollTimeoutElapsed: clientData: nil
]

{ #category : 'Not categorized' }
AIChatWidget >> chat [

	^ chat
]

{ #category : 'Not categorized' }
AIChatWidget >> chat: newChat [

	chat ifNotNil: [ Error signal: 'Chat already set' ].
	chat := newChat.
	chat addDependent: self.
]

{ #category : 'Not categorized' }
AIChatWidget >> codeElementReferencingClassNameColor [

	^ self linkColor
]

{ #category : 'Not categorized' }
AIChatWidget >> createPrimaryWidget: name parent: parent argBlock: argBlock [

	^ parent createScrolledWindow: name , 'ScrolledWindow' argBlock: argBlock
]

{ #category : 'Not categorized' }
AIChatWidget >> createWidgetSystem [

	(scrollBar := self primaryWidget createScrollBar: self primaryWidget name , 'ScrollBar' argBlock: nil)
		manageChild;
		addCallback: XmNvalueChangedCallback
			receiver: self
			selector: #scrollBarValueChanged:clientData:callData:
			clientData: nil;
		addCallback: XmNdragCallback
			receiver: self
			selector: #scrollBarValueChanged:clientData:callData:
			clientData: nil.
	(drawingArea := AIChatWidgetDrawingArea createWidget: self primaryWidget name , 'DrawingArea' parent: self primaryWidget argBlock: nil)
		manageChild;
		addCallback: XmNexposeCallback
			receiver: self
			selector: #drawingAreaExposed:clientData:callData:
			clientData: nil;
		addEventHandler: ButtonPressMask
			receiver: self
			selector: #drawingAreaButtonPress:clientData:callData:
			clientData: nil;
		addEventHandler: PointerMotionMask
			receiver: self
			selector: #drawingAreaPointerMotion:clientData:callData:
			clientData: nil;
		addEventHandler: ButtonReleaseMask
			receiver: self
			selector: #drawingAreaButtonRelease:clientData:callData:
			clientData: nil.
	self primaryWidget setAreas: nil verticalScrollbar: scrollBar workRegion: drawingArea.
]

{ #category : 'Not categorized' }
AIChatWidget >> drawBottomBackground: dc [

	dc pixmap fillRectangle: dc gc x: dc baseLeftInset y: dc y + dc yOffset
		width: ((DPIScaler autoScaleUp: drawingArea width drawable: drawingArea window) - dc rightInset - dc baseLeftInset)
		height: dc padding.
	dc gc setArcMode: ArcPieSlice.
	dc pixmap fillArc: dc gc x: dc baseLeftInset - dc padding y: dc y + dc yOffset - dc padding width: dc padding * 2 height: dc padding * 2 angle1: 64 * 180 angle2: 64 * 90.
	dc pixmap fillArc: dc gc x: ((DPIScaler autoScaleUp: drawingArea width drawable: drawingArea window) - dc rightInset - dc padding) y: dc y + dc yOffset - dc padding width: dc padding * 2 height: dc padding * 2 angle1: 64 * 270 angle2: 64 * 90.
]

{ #category : 'Not categorized' }
AIChatWidget >> drawLeafTextBlock: textBlock dc: dc [

	| drawnAreas |

	dc fontSet: (textBlock isHeadingBlock ifTrue: [ (self class headingFontSetsAtScale: dc scale) at: (textBlock level min: (self class headingFontSetsAtScale: dc scale) size) ] ifFalse: [ self class baseFontSetAtScale: dc scale ]).
	dc ascent: dc fontSet proportional normal ascent.
	dc descent: dc fontSet proportional normal descent.
	^ dc withTextMonospaced: false do: [
		dc withTextBolded: textBlock isHeadingBlock do: [
			dc withTextItalicized: false do: [
				| startY |
				self updateSelectionStartEndX: dc.
				startY := dc y.
				dc withLeftInsetIncreasedBy: (textBlock isCodeBlock ifTrue: [ dc leftInsetCodeBlockIncrement ] ifFalse: [ 0 ]) do: [
					dc x: dc leftInset.
					drawnAreas := self drawTextElementOfTextBlock: textBlock dc: dc ].
				textBlock isCodeBlock ifTrue: [
					self drawMarkerTextBlockCode: textBlock startY: startY dc: dc ].
				drawnAreas ] ] ]
]

{ #category : 'Not categorized' }
AIChatWidget >> drawMarkerTextBlockCode: textBlock startY: startY dc: dc [

	| markerRectangle |

	dc gc setForeground: (dc pixmap getPalette nearestPixelValue: (textBlock isPointedTo ifTrue: [ self pointedToCodeTextBlockColor ] ifFalse: [ Color lightGray ])).
	markerRectangle := Rectangle origin: (dc leftInset + (dc leftInsetCodeBlockIncrement // 4)) @ startY
		extent: (3 * dc scale) rounded @ (dc y - startY).
	dc pixmap fillRectangles: dc gc rectangles: { markerRectangle translateBy: 0 @ dc yOffset }.
	dc interactableAreas add: (AIChatWidgetInteractableArea rectangle: (markerRectangle expandBy: ((5 @ 2) * dc scale) rounded) handler: textBlock).
]

{ #category : 'Not categorized' }
AIChatWidget >> drawMiddleBackground: dc [

	self drawMiddleBackground: dc ascent + dc descent + dc lineSpacing dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawMiddleBackground: height dc: dc [

	dc backgroundColor ifNil: [ ^ self ].
	dc gc setForeground: (dc pixmap getPalette nearestPixelValue: dc backgroundColor).
	dc pixmap fillRectangle: dc gc x: dc baseLeftInset - dc padding y: dc y + dc yOffset
		width: (((DPIScaler autoScaleUp: drawingArea width drawable: drawingArea window) - dc rightInset + dc padding) - (dc baseLeftInset - dc padding))
		height: height
]

{ #category : 'Not categorized' }
AIChatWidget >> drawPendingListMarkers: dc [

	[ dc pendingListMarkers notEmpty ] whileTrue: [
		| leftInset listItemBlock markerString |
		leftInset := dc pendingListMarkers last key.
		listItemBlock := dc pendingListMarkers removeLast value.
		markerString := listItemBlock markerString , (String new: 3 withAll: Character space).
		dc gc setFont: (self class baseFontSetAtScale: dc scale) proportional normal font.
		dc gc setForeground: (dc pixmap getPalette nearestPixelValue: dc textColor).
		dc pixmap drawString: dc gc x: leftInset - ((self class baseFontSetAtScale: dc scale) proportional normal textWidth: markerString drawable: dc pixmap) y: dc y + dc ascent + dc yOffset string: markerString ].
]

{ #category : 'Not categorized' }
AIChatWidget >> drawStringLayout: layout dc: dc [

	| drawnAreas |

	dc gc setFont: dc fontStruct font.
	drawnAreas := OrderedCollection new.
	layout
		do: [ :line |
			line
				do: [ :tabPart |
					tabPart
						do: [ :drawnString |
							| textWidth selectionStartIndex selectionEndIndex |
							selectionStartIndex := (selectionEndPoint notNil and: [ dc selectionStartX < Float infinity and: [ dc selectionEndX > dc x ] ]) ifFalse: [ 0 ] ifTrue: [
								(1 to: drawnString size) findFirst: [ :index | (dc x + (dc fontStruct textWidth: (drawnString copyFrom: 1 to: index) drawable: dc pixmap)) > dc selectionStartX ] ].
							selectionEndIndex := (selectionStartIndex ~= 0) ifFalse: [ 0 ] ifTrue: [
								(1 to: drawnString size) findLast: [ :index | (dc x + (dc fontStruct textWidth: (drawnString copyFrom: 1 to: index - 1) drawable: dc pixmap)) < dc selectionEndX ] ].
							selectionEndIndex ~= 0 ifTrue: [
								| widthBefore stringSelected widthSelected  |
								widthBefore := selectionStartIndex > 1 ifFalse: [ 0 ] ifTrue: [
									| stringBefore |
									stringBefore := drawnString copyFrom: 1 to: selectionStartIndex - 1.
									dc gc setForeground: (dc pixmap getPalette nearestPixelValue: dc textColor).
									dc pixmap drawString: dc gc x: dc x y: dc y + dc ascent + dc yOffset string: stringBefore.
									dc fontStruct textWidth: stringBefore drawable: dc pixmap ].
								stringSelected := drawnString copyFrom: selectionStartIndex to: selectionEndIndex.
								dc selectionStream nextPutAll: stringSelected.
								widthSelected := dc fontStruct textWidth: stringSelected drawable: dc pixmap.
								dc gc setForeground: (dc pixmap getPalette nearestPixelValue: self selectionBackgroundColor).
								dc pixmap fillRectangle: dc gc x: dc x + widthBefore y: dc y + dc yOffset width: widthSelected height: dc ascent + dc descent + dc lineSpacing.
								dc gc setForeground: (dc pixmap getPalette nearestPixelValue: self selectionForegroundColor).
								dc pixmap drawString: dc gc x: dc x + widthBefore y: dc y + dc ascent + dc yOffset string: stringSelected.
								selectionEndIndex < drawnString size ifTrue: [
									dc gc setForeground: (dc pixmap getPalette nearestPixelValue: dc textColor).
									dc pixmap drawString: dc gc x: dc x + widthBefore + widthSelected y: dc y + dc ascent + dc yOffset string: (drawnString copyFrom: selectionEndIndex + 1 to: drawnString size) ].
							] ifFalse: [
								dc gc setForeground: (dc pixmap getPalette nearestPixelValue: dc textColor).
								dc pixmap drawString: dc gc x: dc x y: dc y + dc ascent + dc yOffset string: drawnString ].
							textWidth := dc fontStruct textWidth: drawnString drawable: dc pixmap.
							drawnAreas add: (Rectangle origin: dc x @ dc y extent: textWidth @ (dc ascent + dc descent + dc lineSpacing)).
							dc x: dc x + textWidth ]
						separatedBy: [
							dc x: dc leftInset.
							dc y: dc y + dc ascent + dc descent + dc lineSpacing.
							dc ascent: dc fontSet proportional normal ascent.
							dc descent: dc fontSet proportional normal descent.
							self drawMiddleBackground: dc.
							self updateSelectionStartEndX: dc ] ]
				separatedBy: [
					| newX |
					newX := dc x - dc leftInset // dc tabWidth + 1 * dc tabWidth + dc leftInset.
					selectionEndPoint ifNotNil: [
						(dc x < dc selectionEndX and: [ newX > dc selectionStartX ]) ifTrue: [
							dc selectionStream tab.
							dc gc setForeground: (dc pixmap getPalette nearestPixelValue: self selectionBackgroundColor).
							dc pixmap fillRectangle: dc gc x: dc x y: dc y + dc yOffset width: newX - dc x height: dc ascent + dc descent + dc lineSpacing ] ].
					drawnAreas add: (Rectangle origin: dc x @ dc y extent: (newX - dc x) @ (dc ascent + dc descent + dc lineSpacing)).
					dc x: newX.
					dc x > ((DPIScaler autoScaleUp: drawingArea width drawable: drawingArea window) - dc rightInset) ifTrue: [
						dc x: dc leftInset.
						dc y: dc y + dc ascent + dc descent + dc lineSpacing.
						dc ascent: dc fontSet proportional normal ascent.
						dc descent: dc fontSet proportional normal descent.
						self drawMiddleBackground: dc.
						self updateSelectionStartEndX: dc ] ] ]
		separatedBy: [
			selectionEndPoint ifNotNil: [
				(dc x >= dc selectionStartX and: [ dc x < dc selectionEndX ]) ifTrue: [
					dc selectionStream newLine ] ].
			dc x: dc leftInset.
			dc y: dc y + dc ascent + dc descent + dc lineSpacing.
			dc ascent: dc fontSet proportional normal ascent.
			dc descent: dc fontSet proportional normal descent.
			self drawMiddleBackground: dc.
			self updateSelectionStartEndX: dc ].
	^ drawnAreas
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextBlock: textBlock dc: dc [

	textBlock drawOnChatWidget: self dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextBlockCode: textBlock dc: dc [

	dc withLineSpacing: ((self class baseFontSetAtScale: dc scale) proportional normal height * (25 / 1000)) rounded do: [
		self drawLeafTextBlock: textBlock dc: dc ]
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextBlockCodeChanges: codeChanges dc: dc [

	| outerStartY markerRectangle padding drawnAreas maxEndX |

	outerStartY := dc y.
	padding := ((self class baseFontSetAtScale: dc scale) proportional normal height * (35 / 100)) rounded.
	dc y: dc y + padding.
	dc withLeftInsetIncreasedBy: padding do: [
		dc withRightInsetIncreasedBy: padding do: [
			drawnAreas := self drawLeafTextBlock: codeChanges dc: dc ] ].
	dc y: dc y + padding.
	maxEndX := drawnAreas ifEmpty: [ dc leftInset ] ifNotEmpty: [
		drawnAreas inject: drawnAreas first right into: [ :max :drawnArea | max max: drawnArea right ] ].
	dc gc setForeground: (dc pixmap getPalette nearestPixelValue: Color lightGray).
	markerRectangle := Rectangle origin: dc leftInset @ outerStartY corner: ((maxEndX + padding) min: (DPIScaler autoScaleUp: drawingArea width drawable: drawingArea window) - dc rightInset) @ dc y.
	dc pixmap drawRectangles: dc gc rectangles: { markerRectangle translateBy: 0 @ dc yOffset }.
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextBlockFunctionCalls: textBlock dc: dc [

	| startY |

	startY := dc y.
	dc withTextColor: (textBlock isPointedTo ifTrue: [ Color gray ] ifFalse: [ Color darkGray ]) do: [
		self drawTextBlock: (AIChatTextBlockText text: (AIChatTextElementString string: 'Function calls: ' , (self toggleIndicatorExpanded: textBlock isExpanded))) dc: dc ].
	dc interactableAreas add: (AIChatWidgetInteractableArea rectangle: (Rectangle origin: dc leftInset @ startY corner: dc x @ dc y) handler: textBlock).
	textBlock isExpanded ifTrue: [
		| sequenceBlock |
		sequenceBlock := AIChatTextBlockSequence new.
		textBlock functionCalls do: [ :functionCall |
			sequenceBlock addBlock: ((AIChatTextBlockListItem marker: '*' indentationLevel: 2)
				addBlock: (AIChatTextBlockText text: (AIChatTextElementString string: functionCall displayString));
				yourself) ].
		dc withTextColor: Color darkGray do: [
			dc y: dc y + ((self class baseFontSetAtScale: dc scale) proportional normal height * (1 / 10)) rounded.
			self drawTextBlock: sequenceBlock dc: dc ] ].
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextBlockHeading: textBlock dc: dc [

	self drawLeafTextBlock: textBlock dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextBlockListItem: textBlock dc: dc [

	self drawTextBlockListItemOrNumberedListItem: textBlock dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextBlockListItemOrNumberedListItem: textBlock dc: dc [

	dc withLeftInsetIncreasedBy: dc leftInsetListItemBlockIncrement do: [
		dc pendingListMarkers add: dc leftInset -> textBlock.
		self drawTextBlock: textBlock sequenceBlock dc: dc ]
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextBlockNumberedListItem: textBlock dc: dc [

	self drawTextBlockListItemOrNumberedListItem: textBlock dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextBlockQuote: textBlock dc: dc [

	| outerStartY markerRectangle |

	outerStartY := dc y.
	dc withLeftInsetIncreasedBy: dc leftInsetQuoteBlockIncrement do: [
		self drawTextBlock: textBlock sequenceBlock dc: dc ].
	dc gc setForeground: (dc pixmap getPalette nearestPixelValue: Color lightGray).
	markerRectangle := Rectangle origin: (dc leftInset + (dc leftInsetQuoteBlockIncrement // 4)) @ outerStartY extent: (1 * dc scale) rounded @ (dc y - outerStartY).
	dc pixmap fillRectangles: dc gc rectangles: { markerRectangle translateBy: 0 @ dc yOffset }.
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextBlockSequence: textBlock dc: dc [

	self drawTextBlocks: textBlock blocks dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextBlockText: textBlock dc: dc [

	^ self drawLeafTextBlock: textBlock dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextBlockThought: textBlock dc: dc [

	| topicSuffix startY |

	topicSuffix := ((textBlock isExpanded not and: [ dc textSegment textBlocks size = 1 ]) ifTrue: [ textBlock lastTopicLine ])
		ifNil: [ '' ]
		ifNotNil: [ :lastTopicLine | ' ' , lastTopicLine ].
	startY := dc y.
	dc withTextColor: Color darkGray do: [
		dc withTextColor: (textBlock isPointedTo ifTrue: [ Color gray ] ifFalse: [ dc textColor ]) do: [
			self drawTextBlock: (AIChatTextBlockText text: (AIChatTextElementString string: 'Thoughts ' , (self toggleIndicatorExpanded: textBlock isExpanded) , topicSuffix)) dc: dc ].
		dc interactableAreas add: (AIChatWidgetInteractableArea rectangle: (Rectangle origin: dc leftInset @ startY corner: dc x @ dc y) handler: textBlock).
		textBlock isExpanded ifTrue: [
			dc y: dc y + ((self class baseFontSetAtScale: dc scale) proportional normal height * (1 / 3)) rounded.
			self drawTextBlock: textBlock sequenceBlock dc: dc ] ].
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextBlocks: textBlocks dc: dc [

	| previousTextBlock |

	previousTextBlock := nil.
	textBlocks do: [ :textBlock |
		previousTextBlock ifNotNil: [
			| spacing |
			spacing := ((self class baseFontSetAtScale: dc scale) proportional normal height * (previousTextBlock spacingFactorAfter max: textBlock spacingFactorBefore)) rounded.
			self drawMiddleBackground: spacing dc: dc.
			self updateSelectionStartEndX: spacing dc: dc.
			selectionEndPoint ifNotNil: [
				(dc selectionStartX <= dc leftInset and: [ dc selectionEndX > dc leftInset ]) ifTrue: [
					dc selectionStream newLine.
					dc gc setForeground: (dc pixmap getPalette nearestPixelValue: self selectionBackgroundColor).
					dc pixmap fillRectangle: dc gc x: dc leftInset
						y: dc y + dc yOffset width: (dc fontStruct textWidth: (String with: Character space) drawable: dc pixmap)
						height: spacing ] ].
			dc y: dc y + spacing ].
		self drawTextBlock: textBlock dc: dc.
		previousTextBlock := textBlock ]
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextBlocksOfTextSegment: textSegment dc: dc [

	self drawTextBlocks: textSegment textBlocks dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextElement: textElement dc: dc [

	^ textElement drawOnChatWidget: self dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextElementAction: textElement dc: dc [

	| textColor |

	textColor := textElement isPointedTo ifTrue: [ self pointedToLinkColor ] ifFalse: [ self linkColor ].
	^ dc withTextColor: textColor do: [
			| drawnAreas |
			drawnAreas :=self drawTextElement: textElement element dc: dc.
			dc interactableAreas add: (AIChatWidgetInteractableArea rectangles: drawnAreas handler: textElement).
			drawnAreas ]
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextElementCode: textElement dc: dc [

	^ dc withTextMonospaced: true do: [
		| hasBrowsableReference textColor |
		hasBrowsableReference := dc textElementLink isNil and: [ textElement referencesClass or: [ textElement referencesMethod ] ].
		textColor := hasBrowsableReference
			ifTrue: [ textElement isPointedTo ifTrue: [ self pointedToCodeElementReferencingClassNameColor ] ifFalse: [ self codeElementReferencingClassNameColor ] ]
			ifFalse: [ dc textColor ].
		dc withTextColor: textColor do: [
			| drawnAreas |
			drawnAreas := self drawTextString: textElement codeTextString dc: dc.
			hasBrowsableReference ifTrue: [
				dc interactableAreas add: (AIChatWidgetInteractableArea rectangles: drawnAreas handler: textElement) ].
			drawnAreas ] ]
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextElementEmphasis: textElement dc: dc [

	^ textElement isStrong
		ifTrue: [
			dc withTextBolded: true do: [
				self drawTextElement: textElement element dc: dc ] ]
		ifFalse: [
			dc withTextItalicized: true do: [
				self drawTextElement: textElement element dc: dc ] ]
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextElementLink: textElement dc: dc [

	| textColor |

	textColor := textElement hasBrowsableDestination ifTrue: [ textElement isPointedTo ifTrue: [ self pointedToLinkColor ] ifFalse: [ self linkColor ] ] ifFalse: [ dc textColor ].
	^ dc withTextColor: textColor do: [
		dc withTextElementLink: textElement do: [
			| drawnAreas |
			drawnAreas := self drawTextElement: textElement element dc: dc.
			textElement hasBrowsableDestination ifTrue: [
				dc interactableAreas add: (AIChatWidgetInteractableArea rectangles: drawnAreas handler: textElement) ].
			drawnAreas ] ]
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextElementOfTextBlock: textBlock dc: dc [

	| textElement drawnAreas |

	textElement := textBlock textElement.
	self drawMiddleBackground: dc.
	self drawPendingListMarkers: dc.
	drawnAreas := self drawTextElement: textElement dc: dc.
	selectionEndPoint ifNotNil: [
		(dc x >= dc selectionStartX and: [ dc x < dc selectionEndX ]) ifTrue: [
			dc selectionStream newLine ] ].
	dc y: dc y + dc ascent + dc descent + dc lineSpacing.
	self updateSelectionStartEndX: dc.
	^ drawnAreas
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextElementSequence: textElement dc: dc [

	| drawnAreas |

	drawnAreas := OrderedCollection new.
	textElement elements do: [ :containedTextElement |
		drawnAreas addAll: (self drawTextElement: containedTextElement dc: dc) ].
	^ drawnAreas
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextElementString: textElement dc: dc [

	^ self drawTextString: textElement textString dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextSegment: textSegment dc: dc [

	| startY |
	
	startY := dc y.
	dc
		textSegment: textSegment;
		textColor: textSegment textColor;
		backgroundColor: nil;
		padding: nil.
	textSegment drawOnChatWidget: self dc: dc.
	^ dc y - startY 
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextSegmentDelay: textSegment dc: dc [

	self drawTextBlocksOfTextSegment: textSegment dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextSegmentError: textSegment dc: dc [

	self drawTextBlocksOfTextSegment: textSegment dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextSegmentFunctionCallPermission: textSegment dc: dc [

	self drawTextBlocksOfTextSegment: textSegment dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextSegmentModelCodeChanges: textSegment dc: dc [

	self drawTextBlocksOfTextSegment: textSegment dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextSegmentModelMessage: textSegment dc: dc [

	self drawTextBlocksOfTextSegment: textSegment dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextSegmentSystemInstruction: textSegment dc: dc [

	| startY |

	startY := dc y.
	dc withTextColor: (textSegment isPointedTo ifTrue: [ Color gray ] ifFalse: [ dc textColor ]) do: [
		self drawTextBlock: (AIChatTextBlockText text: (AIChatTextElementString string: 'System Instruction ' , (self toggleIndicatorExpanded: textSegment isExpanded))) dc: dc ].
	dc interactableAreas add: (AIChatWidgetInteractableArea rectangle: (Rectangle origin: dc leftInset @ startY corner: dc x @ dc y) handler: textSegment).
	textSegment isExpanded ifTrue: [
		dc y: dc y + ((self class baseFontSetAtScale: dc scale) proportional normal height * (1 / 3)) rounded.
		self drawTextBlocksOfTextSegment: textSegment dc: dc ]
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextSegmentUserMessage: textSegment dc: dc [

	dc
		backgroundColor: self userMessageBackgroundColor;
		padding: (10 * dc scale) rounded.
	self drawTopBackground: dc.
	dc y: dc y + dc padding.
	self drawTextBlocksOfTextSegment: textSegment dc: dc.
	dc gc setForeground: (dc pixmap getPalette nearestPixelValue: dc backgroundColor).
	self drawBottomBackground: dc.
	dc y: dc y + dc padding.
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextSegments: dc [

	chat textSegments
		do: [ :textSegment |
			| textSegmentHeight |
			textSegmentHeight := textSegment height.
			(textSegmentHeight isNil or: [ 
				((dc y + textSegmentHeight) > (DPIScaler autoScaleUp: scrollBar value * scrollBarValueFactor drawable: drawingArea window) and: [ dc y < ((DPIScaler autoScaleUp: scrollBar value * scrollBarValueFactor drawable: drawingArea window) + (DPIScaler autoScaleUp: drawingArea height drawable: drawingArea window)) ]) or: [
					selectionEndPoint notNil and: [ (dc y + textSegmentHeight) > (selectionStartPoint y min: selectionEndPoint y) and: [ dc y < (selectionStartPoint y max: selectionEndPoint y) ] ] ] ])
						ifFalse: [
							dc y: dc y + textSegmentHeight
						] ifTrue: [
							textSegment height: (self drawTextSegment: textSegment dc: dc) ] ]
		separatedBy: [
			dc y: dc y + ((self class baseFontSetAtScale: dc scale) proportional normal height * (3 / 2)) rounded ].
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTextString: textString dc: dc [

	| fontStyles |

	fontStyles := dc textMonospaced ifTrue: [ dc fontSet monospaced ] ifFalse: [ dc fontSet proportional ].
	dc fontStruct: (dc textBolded
		ifTrue: [ dc textItalicized ifTrue: [ fontStyles boldItalic ] ifFalse: [ fontStyles bold ] ]
		ifFalse: [ dc textItalicized ifTrue: [ fontStyles italic ] ifFalse: [ fontStyles normal ] ]).
	textString layout ifNil: [
		| convertedTextString |
		convertedTextString := textString string isSBString ifTrue: [ textString string ] ifFalse: [
			EsAbstractCodePageConverter current convert: textString string asUtf8Bytes asString
				fromCodePage: EsAbstractCodePageConverter utf8CodePage toCodePage: EsAbstractCodePageConverter current codePage
				bufferSize: nil policy: EsCodePageConversionPolicy new ].
		textString layout: (self layOutString: convertedTextString dc: dc) ].
	^ self drawStringLayout: textString layout dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> drawTopBackground: dc [

	dc gc setForeground: (dc pixmap getPalette nearestPixelValue: dc backgroundColor).
	dc pixmap fillRectangle: dc gc x: dc baseLeftInset y: dc y + dc yOffset
		width: ((DPIScaler autoScaleUp: drawingArea width drawable: drawingArea window) - dc rightInset - dc baseLeftInset)
		height: dc padding.
	dc gc setArcMode: ArcPieSlice.
	dc pixmap fillArc: dc gc x: dc baseLeftInset - dc padding y: dc y + dc yOffset width: dc padding * 2 height: dc padding * 2 angle1: 64 * 90 angle2: 64 * 90.
	dc pixmap fillArc: dc gc x: ((DPIScaler autoScaleUp: drawingArea width drawable: drawingArea window) - dc rightInset - dc padding) y: dc y + dc yOffset width: dc padding * 2 height: dc padding * 2 angle1: 64 * 0 angle2: 64 * 90.
]

{ #category : 'Not categorized' }
AIChatWidget >> drawingAreaAutoScaleChanged [

	chat resetTextSegmentLayout.
	selectionStartPoint := nil.
	selectionEndPoint := nil.
]

{ #category : 'Not categorized' }
AIChatWidget >> drawingAreaButtonPress: ignored clientData: clientData callData: buttonEvent [

	| point |

	buttonEvent button = Button1 ifFalse: [ ^ self ].
	point := (DPIScaler autoScaleUpPoint: buttonEvent point drawable: drawingArea window) + (0 @ (DPIScaler autoScaleUp: scrollBar value * scrollBarValueFactor drawable: drawingArea window)).
	(drawnInteractableAreas detect: [ :interactableArea | interactableArea containsPoint: point ] ifNone: [ nil ])
		ifNotNil: [ :interactableArea |
			interactableArea buttonPressedIn: self ]
		ifNil: [
			(buttonEvent state anyMask: ShiftMask) ifTrue: [
				selectionStartPoint ifNotNil: [
					selectionEndPoint := point.
					CwAppContext default asyncExecInUI: [
						drawingArea redraw ] ]
			] ifFalse: [
				selecting := true.
				selectionStartPoint := point.
				selectionEndPoint := nil.
				CwAppContext default asyncExecInUI: [
					drawingArea redraw ] ] ]
]

{ #category : 'Not categorized' }
AIChatWidget >> drawingAreaButtonRelease: ignored clientData: clientData callData: buttonEvent [

	buttonEvent button = Button1 ifFalse: [ ^ self ].
	selecting := false.
	self removeSelectionScrollTimeout.
]

{ #category : 'Not categorized' }
AIChatWidget >> drawingAreaExposed: ignored clientData: clientData callData: callData [

	| dc spacing |

	(dc := AIChatWidgetDrawingContext new)
		scale: (DPIScaler getDeviceScaleFactor: drawingArea window autoScaleContext) normalized;
		pixmap: (drawingArea window createPixmap: ((DPIScaler autoScaleUp: drawingArea width drawable: drawingArea window) max:
				((DPIScaler autoScaleUp: callData event x drawable: drawingArea window) + (DPIScaler autoScaleUp: callData event width drawable: drawingArea window)))
			height: (DPIScaler autoScaleUp: callData event height drawable: drawingArea window) depth: drawingArea window depth);
		gc: (dc pixmap createGC: CgConstants::None values: nil);
		tabWidth: ((self class baseFontSetAtScale: dc scale) proportional normal textWidth: (String new: 4 withAll: Character space) drawable: dc pixmap);
		baseLeftInset: (20 * dc scale) rounded;
		leftInset: dc baseLeftInset;
		leftInsetCodeBlockIncrement: dc tabWidth;
		leftInsetQuoteBlockIncrement: dc tabWidth;
		leftInsetListItemBlockIncrement: ((self class baseFontSetAtScale: dc scale) proportional normal textWidth: (String new: 8 withAll: Character space) drawable: dc pixmap);
		rightInset: (20 * dc scale) rounded;
		lineSpacing: ((self class baseFontSetAtScale: dc scale) proportional normal height * (5 / 100)) rounded;
		yOffset: ((DPIScaler autoScaleUp: scrollBar value * scrollBarValueFactor drawable: drawingArea window) + (DPIScaler autoScaleUp: callData event y drawable: drawingArea window)) negated;
		y: ((self class baseFontSetAtScale: dc scale) proportional normal height * (3 / 2)) rounded;
		pendingListMarkers: OrderedCollection new;
		interactableAreas: OrderedCollection new;
		selectionStream: (WriteStream on: String new).
	dc pixmap setPalette: (CgIndexedPalette colors: CgIndexedPalette default colors , { self selectionBackgroundColor. self selectionForegroundColor.
		self userMessageBackgroundColor. self pointedToCodeTextBlockColor.
		self codeElementReferencingClassNameColor. self pointedToCodeElementReferencingClassNameColor.
		Color lightGray }).
	dc gc setForeground: (dc pixmap getPalette nearestPixelValue: Color white).
	dc pixmap fillRectangle: dc gc x: 0 y: 0 width: dc pixmap width height: dc pixmap height.
	self drawTextSegments: dc.
	chat isActivelyGenerating ifTrue: [
		dc gc setFont: (self class baseFontSetAtScale: dc scale) proportional normal font; setForeground: (dc pixmap getPalette nearestPixelValue: Color darkGray).
		dc pixmap drawString: dc gc x: dc leftInset y: dc y + (self class baseFontSetAtScale: dc scale) proportional normal ascent + dc yOffset string: '...'.
		dc y: dc y + (self class baseFontSetAtScale: dc scale) proportional normal height ].
	dc pixmap copyArea: drawingArea window gc: dc gc
		srcX: (DPIScaler autoScaleUp: callData event x drawable: drawingArea window) srcY: 0
		srcWidth: (DPIScaler autoScaleUp: callData event width drawable: drawingArea window)
		srcHeight: (DPIScaler autoScaleUp: callData event height drawable: drawingArea window)
		destX: callData event x destY: callData event y destWidth: callData event width destHeight: callData event height.
	spacing := ((self class baseFontSetAtScale: dc scale) proportional normal height * (3 / 2)) rounded.
	scrollBarNextMinMaxValue := DPIScaler autoScaleDown: dc y + (spacing // 2) drawable: drawingArea window.
	scrollBar
		maximum: ((DPIScaler autoScaleDown: dc y + spacing drawable: drawingArea window) max: (scrollBarMinMaxValue + drawingArea height)) + scrollBarValueFactor - 1 // scrollBarValueFactor;
		sliderSize: drawingArea height + scrollBarValueFactor - 1 // scrollBarValueFactor;
		increment: (DPIScaler autoScaleDown: (self class baseFontSetAtScale: dc scale) proportional normal height drawable: drawingArea window) + scrollBarValueFactor - 1 // scrollBarValueFactor;
		pageIncrement: drawingArea height + scrollBarValueFactor - 1 // scrollBarValueFactor.
	drawnInteractableAreas := dc interactableAreas.
	selectedString := dc selectionStream contents.
	dc gc freeGC.
	dc pixmap freePixmap.
]

{ #category : 'Not categorized' }
AIChatWidget >> drawingAreaPointerMotion: ignored clientData: clientData callData: motionEvent [

	| point |

	point := (DPIScaler autoScaleUpPoint: motionEvent point drawable: drawingArea window) + (0 @ (DPIScaler autoScaleUp: scrollBar value * scrollBarValueFactor drawable: drawingArea window)).
	selecting ifTrue: [
		selectionEndPoint := point.
		selectionScrollTimeoutID ifNil: [
			(motionEvent point y between: 0 and: drawingArea height) ifFalse: [
				self addSelectionScrollTimeout ] ].
		CwAppContext default asyncExecInUI: [
			drawingArea redraw ]
	] ifFalse: [
		pointedToInteractableArea ifNotNil: [
			(pointedToInteractableArea containsPoint: point) ifTrue: [
				^ self
			] ifFalse: [
				pointedToInteractableArea pointerLeftIn: self.
				pointedToInteractableArea := nil ] ].
		(pointedToInteractableArea := drawnInteractableAreas detect: [ :interactableArea | interactableArea containsPoint: point ] ifNone: [ ^ self ])
			pointerEnteredIn: self ].
]

{ #category : 'Not categorized' }
AIChatWidget >> initialize [

	super initialize.
	scrollBarValueFactor := DPIScaler autoScaleDown: (self class baseFontSetAtScale: (DPIScaler getDeviceScaleFactor: nil) normalized) proportional normal height for: nil.
	selecting := false.
	selectionScrollTimeoutID := nil.
	selectedString := ''.
	scrollBarMinMaxValue := 0.
	scrollBarNextMinMaxValue := 0.
]

{ #category : 'Not categorized' }
AIChatWidget >> initializeAfterCreate [

	super initializeAfterCreate.
	self primaryWidget
		addCallback: XmNexposeCallback
			receiver: self
			selector: #scrolledWindowExposedOrResized:clientData:callData:
			clientData: nil;
		addCallback: XmNresizeCallback
			receiver: self
			selector: #scrolledWindowExposedOrResized:clientData:callData:
			clientData: nil;
		addCallback: XmNdestroyCallback
			receiver: self
			selector: #scrolledWindowDestroyed:clientData:callData:
			clientData: nil
]

{ #category : 'Not categorized' }
AIChatWidget >> layOutString: textString dc: dc [

	^ Array streamContents: [ :lineStream |
		| x |
		x := dc x.
		((textString class withAll: CldtConstants::LineDelimiter) split: textString)
			do: [ :lineString |
				lineStream nextPut: (Array streamContents: [ :tabPartStream |
					(Character tab split: lineString)
						do: [ :string |
							tabPartStream nextPut: (Array streamContents: [ :drawnStringStream |
								| startIndex |
								startIndex := 1.
								[ startIndex <= string size ] whileTrue: [
									| maxWidth leftIndex rightIndex distance drawnString textWidth |
									maxWidth := (DPIScaler autoScaleUp: drawingArea width drawable: drawingArea window) - dc rightInset - x.
									leftIndex := startIndex.
									rightIndex := string size + 1.
									[ (distance := rightIndex - leftIndex) > 1 ] whileTrue: [
										| width middleIndex |
										middleIndex := leftIndex + (distance // 2).
										width := dc fontStruct textWidth: (string copyFrom: startIndex to: middleIndex) drawable: dc pixmap.
										width <= maxWidth ifTrue: [
											leftIndex := middleIndex.
										] ifFalse: [
											rightIndex := middleIndex ] ].
									leftIndex < string size ifTrue: [
										(string at: leftIndex + 1) isSeparator ifTrue: [
											[ leftIndex < string size and: [ (string at: leftIndex + 1) isSeparator ] ] whileTrue: [ leftIndex := leftIndex + 1 ].
										] ifFalse: [
											| newLeftIndex |
											newLeftIndex := leftIndex.
											[ newLeftIndex >= startIndex and: [ (string at: newLeftIndex) isSeparator not ] ] whileTrue: [ newLeftIndex := newLeftIndex - 1 ].
											(x > dc leftInset or: [ newLeftIndex > startIndex ]) ifTrue: [
												leftIndex := newLeftIndex ] ] ].
									drawnString := string copyFrom: startIndex to: leftIndex.
									drawnStringStream nextPut: drawnString.
									textWidth := dc fontStruct textWidth: drawnString drawable: dc pixmap.
									x := x + textWidth.
									startIndex := leftIndex + 1.
									startIndex <= string size ifTrue: [
										x := dc leftInset ] ] ]) ]
						separatedBy: [
							| newX |
							newX := x - dc leftInset // dc tabWidth + 1 * dc tabWidth + dc leftInset.
							x := newX.
							x > ((DPIScaler autoScaleUp: drawingArea width drawable: drawingArea window) - dc rightInset) ifTrue: [
								x := dc leftInset ] ] ]) ]
			separatedBy: [
				x := dc leftInset ] ]
]

{ #category : 'Not categorized' }
AIChatWidget >> linkColor [

	^ Color darkBlue
]

{ #category : 'Not categorized' }
AIChatWidget >> menu: menu owner: owner [

	drawingArea menu: menu owner: owner
]

{ #category : 'Not categorized' }
AIChatWidget >> pointedToCodeElementReferencingClassNameColor [

	^ self pointedToLinkColor
]

{ #category : 'Not categorized' }
AIChatWidget >> pointedToCodeTextBlockColor [

	^ Color red: (230 bitShift: 8) green: (240 bitShift: 8) blue: (250 bitShift: 8)
]

{ #category : 'Not categorized' }
AIChatWidget >> pointedToLinkColor [

	^ Color blue
]

{ #category : 'Not categorized' }
AIChatWidget >> release [

	super release.
	chat ifNotNil: [
		chat removeDependent: self ]
]

{ #category : 'Not categorized' }
AIChatWidget >> removeSelectionScrollTimeout [

	selectionScrollTimeoutID ifNotNil: [
		CwAppContext default removeTimeout: selectionScrollTimeoutID.
		selectionScrollTimeoutID := nil ]
]

{ #category : 'Not categorized' }
AIChatWidget >> resetTextSegmentLayout [

	CwAppContext default asyncExecInUI: [
		chat resetTextSegmentLayout.
		selecting := false.
		self removeSelectionScrollTimeout.
		selectionStartPoint := nil.
		selectionEndPoint := nil.
		drawingArea redraw ].
]

{ #category : 'Not categorized' }
AIChatWidget >> scrollBarValueChanged: ignored clientData: clientData callData: callData [

	drawingArea redraw
]

{ #category : 'Not categorized' }
AIChatWidget >> scrollToNextUserMessage [

	scrollBarMinMaxValue := scrollBarNextMinMaxValue.
	scrollBar maximum: scrollBarMinMaxValue + drawingArea height + scrollBarValueFactor - 1 // scrollBarValueFactor.
	scrollBar value: scrollBarMinMaxValue // scrollBarValueFactor.
]

{ #category : 'Not categorized' }
AIChatWidget >> scrolledWindowDestroyed: scrolledWindow clientData: clientData callData: callData [

	self removeSelectionScrollTimeout.
	chat ifNotNil: [
		chat removeDependent: self ]
]

{ #category : 'Not categorized' }
AIChatWidget >> scrolledWindowExposedOrResized: scrolledWindow clientData: clientData callData: callData [

	chat resetTextSegmentLayout.
	selectionStartPoint := nil.
	selectionEndPoint := nil.
	drawingArea redraw.
]

{ #category : 'Not categorized' }
AIChatWidget >> selectedString [

	^ selectedString
]

{ #category : 'Not categorized' }
AIChatWidget >> selectionBackgroundColor [

	^ Color selectionBackground
]

{ #category : 'Not categorized' }
AIChatWidget >> selectionForegroundColor [

	^ Color selectionForeground
]

{ #category : 'Not categorized' }
AIChatWidget >> selectionScrollTimeoutElapsed: clientData [

	| relativeSelectionEndY distanceSelectionEndY valueDelta previousValue |

	selectionScrollTimeoutID := nil.
	(selecting and: [ selectionEndPoint notNil ]) ifFalse: [ ^ self ].
	relativeSelectionEndY := selectionEndPoint y - (DPIScaler autoScaleUp: (scrollBar value * scrollBarValueFactor) drawable: drawingArea window).
	(relativeSelectionEndY between: 0 and: (DPIScaler autoScaleUp: drawingArea height drawable: drawingArea window)) ifTrue: [ ^ self ].
	distanceSelectionEndY := relativeSelectionEndY negative ifTrue: [ relativeSelectionEndY abs ] ifFalse: [ relativeSelectionEndY - (DPIScaler autoScaleUp: drawingArea height drawable: drawingArea window) ].
	valueDelta := (((DPIScaler autoScaleDown: distanceSelectionEndY drawable: drawingArea window) // 4 min: scrollBar pageIncrement * scrollBarValueFactor) max: scrollBarValueFactor) * relativeSelectionEndY sign.
	previousValue := scrollBar value * scrollBarValueFactor.
	scrollBar setValue: (previousValue + valueDelta) // scrollBarValueFactor notify: true.
	selectionEndPoint := selectionEndPoint + (0 @ ((DPIScaler autoScaleUp: (scrollBar value * scrollBarValueFactor) drawable: drawingArea window) - (DPIScaler autoScaleUp: previousValue drawable: drawingArea window))).
	self addSelectionScrollTimeout
]

{ #category : 'Not categorized' }
AIChatWidget >> setDrawingAreaBackgroundPixmapNull [

	drawingArea display handle xSetWindowBackgroundPixmap: drawingArea window handle backgroundPixmap: OSPixmap null
]

{ #category : 'Not categorized' }
AIChatWidget >> toggleIndicatorExpanded: isExpanded [

	^ String with: (Character value: (isExpanded ifTrue: [ 16rAC ] ifFalse: [ 16r2D ]))
]

{ #category : 'Not categorized' }
AIChatWidget >> update: ignored [

	drawingArea isRealized ifTrue: [
		drawingArea redraw ]
]

{ #category : 'Not categorized' }
AIChatWidget >> updateSelectionStartEndX: dc [

	self updateSelectionStartEndX: dc ascent + dc descent + dc lineSpacing dc: dc
]

{ #category : 'Not categorized' }
AIChatWidget >> updateSelectionStartEndX: height dc: dc [

	selectionEndPoint ifNotNil: [
		dc selectionStartX: (selectionStartPoint y <= dc y ifTrue: [ dc leftInset ] ifFalse: [
			selectionStartPoint y < (dc y + height) ifTrue: [ selectionStartPoint x ] ifFalse: [ Float infinity ] ]).
		dc selectionEndX: (selectionEndPoint y <= dc y ifTrue: [ dc leftInset ] ifFalse: [
			selectionEndPoint y < (dc y + height) ifTrue: [ selectionEndPoint x ] ifFalse: [ Float infinity ] ]).
		dc selectionEndX < dc selectionStartX ifTrue: [
			| newStartX |
			newStartX := dc selectionEndX.
			dc selectionEndX: dc selectionStartX.
			dc selectionStartX: newStartX ] ]
]

{ #category : 'Not categorized' }
AIChatWidget >> userMessageBackgroundColor [

	^ Color gray: 0.97
]
