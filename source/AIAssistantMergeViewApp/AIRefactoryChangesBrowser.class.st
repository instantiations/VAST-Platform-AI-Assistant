Class {
	#name : 'AIRefactoryChangesBrowser',
	#superclass : 'EtWindow',
	#instVars : [
		'changes',
		'visibleChanges',
		'showOnlyLastChanges',
		'applicationListWidget',
		'selectedApplication',
		'leftEditor',
		'rightEditor',
		'comparer',
		'isScrolling',
		'classNamesListWidget',
		'selectedClassname',
		'selectedChange',
		'textMenu2',
		'changesListWidget',
		'hasCompilerError'
	],
	#category : 'AIAssistantMergeViewApp'
}

{ #category : 'Instance Creation' }
AIRefactoryChangesBrowser class >> openOn: aCollectionOfRefactoryChanges [
	| browser |
	browser := self new.
	browser initializeWithChanges: aCollectionOfRefactoryChanges.
	browser open.
	^browser
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> actualClass [
	"Answers the class of the selected method. Nil if no method was selectd"

	^selectedChange ifNotNil: [selectedChange changeClass]
]

{ #category : 'Actions' }
AIRefactoryChangesBrowser >> applicationSelected: selectedItem [

	| classNames |

	selectedApplication := selectedItem.
	classNames := self classNames.
	classNamesListWidget items: classNames.

	classNames notEmpty
		ifTrue: [self restoreSelection: selectedClassname in: classNamesListWidget items: classNames]
		ifFalse: [
			selectedChange := nil.
			changesListWidget deleteAllItems]
]

{ #category : 'Accessing' }
AIRefactoryChangesBrowser >> applications [

	^(visibleChanges collect: [:each | each application]) asSet
		asSortedCollection: [:a :b | a name <= b name]
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> baseClassNameFor: aClassDisplayName [

	aClassDisplayName ifNil: [^nil].
	^aClassDisplayName copyUpTo: Character space
]

{ #category : 'Toolbar' }
AIRefactoryChangesBrowser >> browseHierarchy [
	| selectedClass |
	
	selectedClass := selectedClassname ifNotNil: [:n | Smalltalk at: (self baseClassNameFor: n) asSymbol ifAbsent: [ nil ]].
	selectedClass ifNotNil:[
		self execShortOperation: [
			((self browser: #classes) on: selectedClass) 
				owningImage: self owningImage;  
				open]]
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> caProvideContextFor: aTextWidget [
	
	| contextClass |
	contextClass := System globalNamespace classAt: #StsCodeAssistBrowserContext ifAbsent: [^nil].
	^contextClass on: self
]

{ #category : 'Actions' }
AIRefactoryChangesBrowser >> cancel [
	self close
]

{ #category : 'Actions' }
AIRefactoryChangesBrowser >> changeSelected: selectedChangeObject [

	"If nothing is selected, gracefully fallback to show the class change, if any."
	selectedChangeObject isNil ifTrue: [^self showEmptyEditors].

	selectedChange := selectedChangeObject.
	selectedChange displayInMergeBrowser: self
]

{ #category : 'Accessing' }
AIRefactoryChangesBrowser >> changesForClass [

	| changesForSelected |
	selectedClassname ifNil: [^OrderedCollection new].
	changesForSelected := visibleChanges select: [:each |
		each application = selectedApplication
			and: [each displayClassName = selectedClassname]].
	^(changesForSelected asSortedCollection: [:a :b | a sortPriorityAgainst: b]) asOrderedCollection
]

{ #category : 'Accessing' }
AIRefactoryChangesBrowser >> classNames [

	| changesForApp |

	selectedApplication ifNil: [^OrderedCollection new].
	changesForApp := visibleChanges select: [:each | each application = selectedApplication].
	^(changesForApp collect: [:each | each displayClassName]) asSet asSortedCollection
]

{ #category : 'Toolbar' }
AIRefactoryChangesBrowser >> classReferences [

	selectedClassname
		ifNotNil: [:n | self owningImage allMethodsReferencingLiteral: (self baseClassNameFor: n) asSymbol]
]

{ #category : 'Actions' }
AIRefactoryChangesBrowser >> classnameSelected: selectedItem [

	| changesToShow previousChange |

	previousChange := selectedChange.
	selectedChange := nil.
	selectedClassname := selectedItem.

	changesToShow := self changesForClass.
	changesListWidget items: changesToShow.
	changesToShow notEmpty
		ifTrue: [self restoreSelection: previousChange in: changesListWidget items: changesToShow]
		ifFalse: [changesListWidget deselectAllItems]
]

{ #category : 'accessing' }
AIRefactoryChangesBrowser >> compilerError: error [
	| errorPos source categoryComment prefix filteredPrefix |
	
	hasCompilerError := true.
	
	rightEditor == nil ifTrue: [^nil].
	
	source := (selectedChange respondsTo: #source) 
		ifTrue: [ selectedChange source ] 
		ifFalse: [ '' ].
		
	categoryComment := selectedChange isMethodChange
		ifTrue: [ | dummy | 
			dummy := selectedChange formattedSource: 'a' withCategories: selectedChange protocols.
			dummy copyFrom: 1 to: dummy size - 1 ] 
		ifFalse: [ '' ].
		
	prefix := categoryComment , (source copyFrom: 1 to: (((error startPosition - 1) min: source size) max: 0)).
	filteredPrefix := EmTextCompatibilityFilter sourceFilter endOfLineSequence: String lf; filter: prefix.	
	errorPos := filteredPrefix size.
	
	rightEditor editable: true.
	rightEditor
		setInputFocus;
		insertAndShow: errorPos value: error message;
		setSelection: errorPos @ (errorPos + error message size).
	rightEditor editable: false
]

{ #category : 'Internal' }
AIRefactoryChangesBrowser >> createDiffRegionUnder: aTopWidget [
	| sash mergeButton cancelButton discardButton showOnlyLastChangesCheckbox topAttachment |
	sash := self newSash: XmVERTICAL.

	leftEditor := (self defaultWidgetParent
		stsCreateScrolledColorTextWidget: 'leftEditor'
		argBlock: [:w |
			self stsSetFontListFor: w.
			w
				owner: self;
				editMode: XmMULTILINEEDIT;
				scrollHorizontal: true;
				wordWrap: false;
				tabSpacing: EmTextCompatibilityFilter tabSize]) manageChild.
	leftEditor menu: self textMenu owner: self.
	self addTargetTextWidgetCallbacks: leftEditor.

	rightEditor := (self defaultWidgetParent
		stsCreateScrolledColorTextWidget: 'rightEditor'
		argBlock: [:w |
			self stsSetFontListFor: w.
			w
				owner: self;
				editMode: XmMULTILINEEDIT;
				scrollHorizontal: true;
				wordWrap: false;
				tabSpacing: EmTextCompatibilityFilter tabSize]) manageChild.
	rightEditor menu: self textMenu2 owner: self.
	self addTargetTextWidgetCallbacks: rightEditor.

	mergeButton := (self defaultWidgetParent
		createPushButton: 'Merge'
		argBlock: [ :w |
			w
				labelString: 'Merge'])
		addCallback: XmNactivateCallback
			receiver: self
			selector: #merge
			clientData: nil;
		manageChild.

	cancelButton := (self defaultWidgetParent
		createPushButton: 'Cancel'
		argBlock: [ :w |
			w
				labelString: 'Cancel'])
		addCallback: XmNactivateCallback
			receiver: self
			selector: #cancel
			clientData: nil;
		manageChild.

	discardButton := (self defaultWidgetParent
		createPushButton: 'Discard'
		argBlock: [ :w |
			w
				labelString: 'Discard'])
		addCallback: XmNactivateCallback
			receiver: self
			selector: #discard
			clientData: nil;
		manageChild.

	showOnlyLastChangesCheckbox := (self defaultWidgetParent
		createToggleButton: 'showOnlyLastChanges'
		argBlock: [ :w |
			w
				labelString: 'Show only last changes';
				set: showOnlyLastChanges])
		addCallback: XmNvalueChangedCallback
			receiver: self
			selector: #showOnlyLastChangesChanged:clientData:callData:
			clientData: nil;
		manageChild.

	topAttachment := aTopWidget ifNil: [ XmATTACHFORM ] ifNotNil: [ XmATTACHWIDGET ].

	sash setValuesBlock: [:w |
		w
			topAttachment: topAttachment;
			topWidget: aTopWidget;
			leftAttachment: XmATTACHPOSITION;
			leftPosition: 50;
			bottomAttachment: XmATTACHFORM;
			bottomOffset: 35].

	leftEditor parent setValuesBlock: [:w |
		w
			topAttachment: topAttachment;
			topWidget: aTopWidget;
			leftAttachment: XmATTACHFORM;
			rightAttachment: XmATTACHWIDGET;
			rightWidget: sash;
			bottomAttachment: XmATTACHFORM;
			bottomOffset: 35].

	rightEditor parent setValuesBlock: [:w |
		w
			topAttachment: topAttachment;
			topWidget: aTopWidget;
			leftAttachment: XmATTACHWIDGET;
			leftWidget: sash;
			rightAttachment: XmATTACHFORM;
			bottomAttachment: XmATTACHFORM;
			bottomOffset: 35].

	mergeButton setValuesBlock: [:w |
		w
			bottomAttachment: XmATTACHFORM;
			bottomOffset: 5;
			rightAttachment: XmATTACHFORM;
			rightOffset: 5].

	cancelButton setValuesBlock: [:w |
		w
			bottomAttachment: XmATTACHFORM;
			bottomOffset: 5;
			rightAttachment: XmATTACHWIDGET;
			rightWidget: mergeButton;
			rightOffset: 5].

	discardButton setValuesBlock: [:w |
		w
			bottomAttachment: XmATTACHFORM;
			bottomOffset: 5;
			rightAttachment: XmATTACHWIDGET;
			rightWidget: cancelButton;
			rightOffset: 5].

	showOnlyLastChangesCheckbox setValuesBlock: [:w |
		w
			bottomAttachment: XmATTACHFORM;
			bottomOffset: 5;
			leftAttachment: XmATTACHFORM;
			leftOffset: 5].
]

{ #category : 'Initialization',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> createWorkRegion [
	| topHorizontalSash middleVerticalSash1 middleVerticalSash2 toolBar |
	
	toolBar := self stsToolBar.

	topHorizontalSash := self newSash: XmHORIZONTAL.
	middleVerticalSash1 := self newSash: XmVERTICAL.
	middleVerticalSash2 := self newSash: XmVERTICAL.

	applicationListWidget := self 
		newListWidget: #applications
		changeSelector: #applicationSelected:
		printBlock: [:app | app name]
		statusBlock: nil
		initialSelection: nil
		returnItems: true.
	
	classNamesListWidget := self 
		newListWidget: #classNames
		changeSelector: #classnameSelected:
		printBlock: [:cls | cls ]
		statusBlock: nil
		initialSelection: nil
		returnItems: true.

	changesListWidget := self 
		newListWidget: #changesForClass
		changeSelector: #changeSelected:
		printBlock: [:m | m listviewDisplayString ]
		statusBlock: nil
		initialSelection: nil
		returnItems: true.

	toolBar notNil
		ifTrue: [
			toolBar setValuesBlock: [:w |
				w
					topAttachment: XmATTACHFORM;
					leftAttachment: XmATTACHFORM;
					rightAttachment: XmATTACHFORM]].

	topHorizontalSash setValuesBlock: [:w |
		w
			topAttachment: XmATTACHPOSITION;
			topPosition: 30;
			leftAttachment: XmATTACHFORM;
			rightAttachment: XmATTACHFORM ].

	"First sash at 33%"
	middleVerticalSash1 setValuesBlock: [:w |
		toolBar isNil
			ifTrue: [w topAttachment: XmATTACHFORM]
			ifFalse: [
				w
					topAttachment: XmATTACHWIDGET;
					topWidget: toolBar].
		w
			bottomAttachment: XmATTACHWIDGET;
			bottomWidget: topHorizontalSash;
			leftAttachment: XmATTACHPOSITION;
			leftPosition: 33 ].

	"Second sash at 66%"
	middleVerticalSash2 setValuesBlock: [:w |
		toolBar isNil
			ifTrue: [w topAttachment: XmATTACHFORM]
			ifFalse: [
				w
					topAttachment: XmATTACHWIDGET;
					topWidget: toolBar].
		w
			bottomAttachment: XmATTACHWIDGET;
			bottomWidget: topHorizontalSash;
			leftAttachment: XmATTACHPOSITION;
			leftPosition: 66 ].

	applicationListWidget parent setValuesBlock: [:w |
		toolBar isNil
			ifTrue: [w topAttachment: XmATTACHFORM]
			ifFalse: [
				w
					topAttachment: XmATTACHWIDGET;
					topWidget: toolBar].
		w
			leftAttachment: XmATTACHFORM;
			rightAttachment: XmATTACHWIDGET;
			rightWidget: middleVerticalSash1;
			bottomAttachment: XmATTACHWIDGET;
			bottomWidget: topHorizontalSash ].

	classNamesListWidget parent setValuesBlock: [:w |
		toolBar isNil
			ifTrue: [w topAttachment: XmATTACHFORM]
			ifFalse: [
				w
					topAttachment: XmATTACHWIDGET;
					topWidget: toolBar].
		w
			leftAttachment: XmATTACHWIDGET;
			leftWidget: middleVerticalSash1;
			rightAttachment: XmATTACHWIDGET;
			rightWidget: middleVerticalSash2;
			bottomAttachment: XmATTACHWIDGET;
			bottomWidget: topHorizontalSash ].

	changesListWidget parent setValuesBlock: [:w |
		toolBar isNil
			ifTrue: [w topAttachment: XmATTACHFORM]
			ifFalse: [
				w
					topAttachment: XmATTACHWIDGET;
					topWidget: toolBar].
		w
			leftAttachment: XmATTACHWIDGET;
			leftWidget: middleVerticalSash2;
			rightAttachment: XmATTACHFORM;
			bottomAttachment: XmATTACHWIDGET;
			bottomWidget: topHorizontalSash ].

	self createDiffRegionUnder: topHorizontalSash
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> deduplicateChanges: anOrderedCollection [
	"A common behavior with LLMs when using tools, especially for code generation is that they will call the tool again for the same code entity when they want to 'correct' previous calls. 
	 When this is done in a single model response, it does not make sense to present the user with those intermediate calls, we adopt a 'last change wins' strategy."

	| deduplicatedChanges keysSeen |
	deduplicatedChanges := OrderedCollection new.
	keysSeen := Set new.
	anOrderedCollection reverseDo: [:change | | key |
		key := change entityRepresentationKey.
		(keysSeen includes: key) ifFalse: [
			keysSeen add: key.
			deduplicatedChanges addFirst: change ]].
	^ deduplicatedChanges
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> defaultTextMenu [
	"Allows any SubApplication to customize the menus of the merge view."

	| aMenu orderedApps |
	aMenu := super defaultTextMenu.
	orderedApps := OrderedCollection new.
	SubApplication currentlyLoaded reverseDo: [:app |
		(app respondsTo: #addToDefaultTextMenu:browser:) ifTrue: [
			(app respondsTo: #menuExtensionOrder)
				ifTrue: [
					app menuExtensionOrder isNil
						ifTrue:  [ app addToDefaultTextMenu: aMenu browser: self ]
						ifFalse: [ orderedApps add: app ] ]
				ifFalse: [ app addToDefaultTextMenu: aMenu browser: self ] ]
	].
	(orderedApps asSortedCollection: [:a :b | a menuExtensionOrder < b menuExtensionOrder ])
		do: [:app | app addToDefaultTextMenu: aMenu browser: self ].
	^aMenu
]

{ #category : 'Actions' }
AIRefactoryChangesBrowser >> discard [

	visibleChanges remove: selectedChange.
	changes remove: selectedChange.
	visibleChanges isEmpty ifTrue: [^self close].
	self refresh
]

{ #category : 'Toolbar' }
AIRefactoryChangesBrowser >> editApplication [

	selectedApplication ifNotNil:[ selectedApplication editApplication ]
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> highlightAllDifferences [

	| firstLeftPos firstRightPos |

	"1. Apply background styles to full lines"
	comparer unEqualRuns do: [:runLines | 	| runChars |
		runChars := comparer convertRunToCharacterLocations: runLines.
		"Left Editor (Removed lines -> Marker 1 Light Red)"
		self markerRange: (runChars at: 1) x to: (runChars at: 2) x on: leftEditor markerNumber: 1.
		"Right Editor (Added lines -> Marker 2 Light Green)"
		self markerRange: (runChars at: 1) y to: (runChars at: 2) y on: rightEditor markerNumber: 2.
		firstLeftPos ifNil: [firstLeftPos := ((runChars at: 1) x - 1) max: 0].
		firstRightPos ifNil: [firstRightPos := ((runChars at: 1) y - 1) max: 0].
	].

	firstLeftPos ifNotNil: [leftEditor showPosition: firstLeftPos].
	firstRightPos ifNotNil: [rightEditor showPosition: firstRightPos].
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> implementors [
	"Browse the implementors of the selected method name."

	selectedChange ifNotNil: [
		selectedChange isMethodChange
			ifTrue: [self owningImage allMethodsNamed: selectedChange selector]]
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> includeEditMenu [
	^ false
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> includeFileMenu [
	^ false
]

{ #category : 'Initialization' }
AIRefactoryChangesBrowser >> initializeAfterRealize [
	"The widgets are now fully created. Populate them with initial data."

	| spt |
	super initializeAfterRealize.

	leftEditor stsConfigureAfterCreationFor: self.
	rightEditor stsConfigureAfterCreationFor: self.

	"Inject code assist"
	spt := Smalltalk classAt: #StsPowerTools ifAbsent: [nil].
	(spt notNil and: [spt enabled]) ifTrue: [
		leftEditor notNil ifTrue: [
			(self stsRequestCodeAssistOn: leftEditor contextProvider: self)
				ifNotNil: [:codeAssist | codeAssist connect]].
		rightEditor notNil ifTrue: [
			(self stsRequestCodeAssistOn: rightEditor contextProvider: self)
				ifNotNil: [:codeAssist | codeAssist connect]].
	].

	self showEmptyEditors
]

{ #category : 'Initialization',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> initializeComparer [
	"Initialize the comparer with the text from our editors."
	| c |

	"Backwards compatibility check: If the highly optimized EsStringDiffApp and StsTabbedBrowserApp are present, 
	 we should use its native StsStringComparer instead of our own."
	(Smalltalk includesKey: #StsStringComparer)
		ifTrue: [c := (Smalltalk at: #StsStringComparer) new]
		ifFalse: [c := AIDMPStringComparer new].
		
	comparer := c
		string1: leftEditor getString;
		string2: rightEditor getString;
		compare;
		yourself.
]

{ #category : 'Initialization',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> initializeVisibleChanges [
	"It's important that the collection object in visibleChanges instvar is not the same collection object as the one in the changes instvar"

	visibleChanges :=
		showOnlyLastChanges ifTrue: [self deduplicateChanges: changes] ifFalse: [changes copy]
]

{ #category : 'Initialization',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> initializeWithChanges: aCollection [

	changes := OrderedCollection withAll: aCollection.
	showOnlyLastChanges := true.
	self initializeVisibleChanges.
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> isMethodSelected [
	
	^self isOneMethodSelected
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> isOneClassSelected [

	^self actualClass notNil
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> isOneMethodSelected [

	^selectedChange notNil and: [selectedChange isMethodChange]
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> markerRange: startChar to: endChar on: editor markerNumber: markerNumber [

	| start end |
	start := ((startChar - 1) max: 0) min: editor getLastPosition.
	end := ((endChar - 1) max: 0) min: editor getLastPosition.
	end > start ifTrue: [
		editor setHighlight: start @ end mode: XmHIGHLIGHTSELECTED.
	].
]

{ #category : 'Actions' }
AIRefactoryChangesBrowser >> merge [

	hasCompilerError := false.

	[selectedChange executeWithController: self]
		on: Error
		do: [:ex |
			self owningImage message: 'Error applying change: ' , ex description.
			^self].

	hasCompilerError ifFalse: [self discard]
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> newListWidget: listSelector changeSelector: changeSelector printBlock: printBlock statusBlock: statusBlock initialSelection: initialSelection returnItems: returnItemsNotPositions [

	"Private - Answer a new list widget using the arguments."

	| newWidget itemColorBlock itemStatusBlock attributeBlock maxWidth |
	self stsUseEnhancedListWidgets
		ifFalse: [
			^super 
				newListWidget: listSelector
				changeSelector: changeSelector
				printBlock: printBlock
				statusBlock: statusBlock
				initialSelection: initialSelection
				returnItems: returnItemsNotPositions].

	itemColorBlock := self stsItemColorBlockFor: listSelector.
	itemStatusBlock := (self stsStatusBlockFor: listSelector) ifNil: [statusBlock].
	attributeBlock := self stsAttributeBlockFor: listSelector.
	maxWidth := 0.

	newWidget :=
		EwTableList
			createScrolledManagedWidget: listSelector asString
			parent: self defaultWidgetParent
			argBlock: [:w |
				self stsShouldSetListFonts ifTrue: [self setFontListFor: w].
				StsPowerTools enhancedListColor isNil ifFalse: [
					w backgroundColor: StsPowerTools enhancedListColor].
				w
					scrollHorizontal: self listHorizontalScrollBarHint;
					selectionPolicy: XmBROWSESELECT;
					items: (self perform: listSelector);
					selectedItems: (initialSelection isNil ifTrue: [#()] ifFalse: [Array with: initialSelection]);
					itemHeight: nil;
					editable: false;
					headingHeight: self stsHeadingHeight;
					rowSeparators: false;
					separatorsToExtremes: true;
					columns: (OrderedCollection new
						add: (EwTableColumn new
							editable: false;
							verticalSeparatorThickness: 0;
							verticalAlignment: XmALIGNMENTCENTER;
							width: 256;
							addCallback: EwConstants::XmNcellValueCallback
								receiver: [:widget :clientData :callData | | color |
									callData value: (printBlock value: callData item).
									itemStatusBlock isNil
										ifFalse: [| image |
											(image := itemStatusBlock value: callData item) isNil
												ifFalse: [callData value: (WbLabeledImage tightImage: image label: callData value)]].
									attributeBlock isNil
										ifFalse: [| images |
											(images := attributeBlock value: callData item) isEmpty
												ifFalse: [
													images do: [:image |
														callData value: (WbLabeledImage tightImage: callData value label: image)]]].
									maxWidth := maxWidth max: (newWidget rc isNil
										ifTrue: [0] 
										ifFalse: [callData value ewWidthUsing: newWidget rc]) + 4.
									(itemColorBlock notNil and: [(color := itemColorBlock value: callData item) notNil])
										ifTrue: [
											callData 
												foregroundColor: color;
												selectionBackgroundColor: color]]
								selector: #value:value:value:
								clientData: nil;
							yourself);
						yourself)].
	self 
		stsDragDropAdaptersFor: newWidget 
		named: listSelector
		itemStatusBlock: itemStatusBlock.

	newWidget focusProxy
		addEventHandler: KeyPressMask
			receiver: [:widget :clientData :callData |
				self stsHoverHelpWindowHide]
			selector: #value:value:value:
			clientData: nil.

	newWidget basicWidget
		addEventHandler: PointerMotionMask
		receiver: [:widget :clientData :callData | 
			self stsEnhancedListHoverHelp ifTrue: [| item row point selected color value |
				(point := self stsItemPointFor: newWidget visibleAt: callData point) notNil
					ifTrue: [
						((row := newWidget indexAtPoint: callData point) notNil
							and: [(item := newWidget itemAt: row) notNil])
							ifTrue: [
								value := (attributeBlock isNil 
									or: [(value := (attributeBlock value: item) select: [:each | each isString]) isEmpty])
									ifTrue: [String new]
									ifFalse: [' ', value first].								
								selected := newWidget highlightedItemIndexes includes: row.
								self 
									stsHoverHelpWidget: newWidget;
									stsHoverHelpWindowShow: (printBlock value: item), value
										at: (newWidget translateCoords: (point + (itemStatusBlock isNil 
											ifTrue: [0] 
											ifFalse: [((itemStatusBlock value: item) width + 2) @ 0])))
										foreColor: (selected 
											ifTrue: [CwList selectionForegroundColor] 
											ifFalse: [
												(itemColorBlock notNil and: [(color := itemColorBlock value: item) notNil])
													ifTrue: [color]
													ifFalse: [newWidget foregroundColor]])
										backColor: (selected
											ifTrue: [
												(itemColorBlock notNil and: [(color := itemColorBlock value: item) notNil])
													ifTrue: [color]
													ifFalse: [CwList selectionBackgroundColor]] 
											ifFalse: [newWidget backgroundColor])]]
					ifFalse: [self stsHoverHelpWindowHide]]] 
		selector: #value:value:value:
		clientData: nil;

		addCallback: XmNresizeCallback
		receiver: [:widget :clientData :callData |
			(widget propertyAt: #pendingResize) == true ifFalse: [
				widget propertyAt: #pendingResize put: true.
				CwAppContext default asyncExecInUI: [
					newWidget deferRefreshWhile: [
						newWidget columns last width: ((newWidget workWidth max: maxWidth) max: 256).
						widget propertyAt: #pendingResize put: false]]]]
		selector: #value:value:value:
		clientData: nil.
	CwAppContext default asyncExecInUI: [
		newWidget basicWidget isDestroyed ifFalse: [
			newWidget basicWidget callResizeCallback]].

	newWidget
		addCallback: XmNbrowseSelectionCallback
		receiver: self
		selector:
			(returnItemsNotPositions
				ifTrue: [#selectListItem:clientData:callData:]
				ifFalse: [#selectListPosition:clientData:callData:])
		clientData: changeSelector ;

		addCallback: XmNmodifyVerifyCallback
		receiver: self
		selector: #selectionChangeVerify:clientData:callData:
		clientData: nil.

	^newWidget
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> paddingStyle [
	"Return the Scintilla custom style ID used for padding lines"
	^51
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> refresh [

	| uniqueApps |

	uniqueApps := self applications asArray.

	applicationListWidget items: uniqueApps.

	uniqueApps notEmpty
		ifTrue: [
			self restoreSelection: selectedApplication in: applicationListWidget items: uniqueApps]
		ifFalse: [
			classNamesListWidget deleteAllItems.
			changesListWidget deleteAllItems]
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> restoreSelection: previousSelection in: listWidget items: items [
	| index |
	items isEmpty ifTrue: [^self].
	index := previousSelection ifNotNil: [items indexOf: previousSelection] ifNil: [0].
	index = 0 ifTrue: [index := 1].
	listWidget selectPos: index notify: true
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> selectedClass [

	^self actualClass
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> selectedClasses [

	^self actualClass ifNotNil: [:c | Array with: c] ifNil: [#()]
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> selectedMethod [
	
	^(self isOneMethodSelected and: [self actualClass notNil])
		ifTrue: [self actualClass compiledMethodAt: selectedChange selector ifAbsent: [nil]]
		ifFalse: [nil]
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> selectedMethods [

	^self selectedMethod ifNotNil: [:m | Array with: m] ifNil: [#()]
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> showEmptyEditors [

	self updateDiffViewLeft: '' right: ''.
]

{ #category : 'Actions',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> showOnlyLastChangesChanged: widget clientData: clientData callData: callData [

	showOnlyLastChanges := callData set.
	self initializeVisibleChanges.
	self refresh
]

{ #category : 'Toolbar',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> stsDefaultToolBar [

	^OrderedCollection new
		addAll: #(
			#menuFileNew
			#menuFileOpen
			#space
			#menuFileSaveImage
			#space
			#menuEditCopy
			#space
			"#menuEditUndo"
			#space
			#menuEditFindReplace
			#space
			#menuEditExecute
			#menuEditDisplay
			#menuEditInspect
			#stsMenuEditDebug
			#space
			#stsSenders
			#stsImplementors
			#space
			#classReferences
			#browseHierarchy
			#browseClass
			#space
			#editApplication
			#stsOpenApplicationManager
			#stsConfigureApplication
			#stsOpenConfigMapsBrowser
			#space
			#menuFileSetBrowserFont
			#stsSetBrowserColors
		);
		yourself
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> stsIsShowingParseTreeFriendlyText [

	^true
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> stsItemColorBlockFor: widgetName [

	widgetName == #applications
		ifTrue: [^[:app | (StsApplicationManager stsCacheEntriesFor: app) value]].

	widgetName == #classNames
		ifTrue: [
			^[:clName | | colorUnreleasedClasses cl |
				cl := Smalltalk at: (self baseClassNameFor: clName) asSymbol ifAbsent: [nil].
				(StsPowerTools useItemColors
					and: [(colorUnreleasedClasses := StsPowerTools colorUnreleasedClasses) notNil])
						ifTrue: [
							cl isNil
								ifTrue: [
									selectedApplication isScratch
										ifTrue: [StsPowerTools colorScratchClasses]
										ifFalse: [colorUnreleasedClasses]]
								ifFalse: [
									(EtTools managerInterface
										isClassReleased: cl
										in: selectedApplication)
											ifTrue: [nil]
											ifFalse: [
												selectedApplication isScratch
													ifTrue: [StsPowerTools colorScratchClasses]
													ifFalse: [
														(cl isEditionIn: selectedApplication)
															ifTrue: [colorUnreleasedClasses]
															ifFalse: [
																StsPowerTools
																	colorUnreleasedClassVersions]]]]]
						ifFalse: [nil]]].

	widgetName == #changesForClass
		ifTrue: [
			^[:change |
				((change isKindOf: RemoveClassChange) or: [change isKindOf: RemoveMethodChange])
					ifTrue: [Color red]
					ifFalse: [Color darkGreen]]].

	^super stsItemColorBlockFor: widgetName
]

{ #category : 'Toolbar' }
AIRefactoryChangesBrowser >> stsOpenApplicationManager [

	selectedApplication isNil
		ifTrue: [super stsOpenApplicationManager]
		ifFalse: [self stsManageSelectedApplication: selectedApplication name]
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> stsStatusBlockFor: widgetName [
	widgetName == #applications
		ifTrue: [
			^[:app | (StsApplicationManager stsCacheEntriesFor: app) key]].

	widgetName == #classNames
		ifTrue: [
			^[:clName | | cl |
				cl := Smalltalk at: (self baseClassNameFor: clName) asSymbol ifAbsent: [nil].
				cl isNil 
					ifTrue: [
						selectedApplication isScratch
							ifTrue: [self stsImageNamed: StsPowerTools iconScratchClasses]
							ifFalse: [self stsImageNamed: StsPowerTools iconUnreleasedDefinedClasses]
					]
					ifFalse: [
						((EtTools managerInterface isClassReleased: cl in: selectedApplication) 
							or: [(self stsSuperUser or: [(selectedApplication ownerOf: cl) == EmUser current]) not])
							ifTrue: [
								cl == selectedApplication
									ifTrue: [self stsImageNamed: StsPowerTools iconMarkedApplications]
									ifFalse: [
										cl controller == selectedApplication
											ifTrue: [self stsImageNamed: StsPowerTools iconDefinedClasses]
											ifFalse: [self stsImageNamed: StsPowerTools iconExtendedClasses]]]
							ifFalse: [
								selectedApplication isScratch
									ifTrue: [
										cl == selectedApplication
											ifTrue: [self stsImageNamed: StsPowerTools iconScratchApplications]
											ifFalse: [self stsImageNamed: StsPowerTools iconScratchClasses]]
									ifFalse: [
										cl == selectedApplication
											ifTrue: [self stsImageNamed: StsPowerTools iconMarkedModifiedApplications]
											ifFalse: [
												cl controller == selectedApplication
													ifTrue: [self stsImageNamed: StsPowerTools iconUnreleasedDefinedClasses]
													ifFalse: [self stsImageNamed: StsPowerTools iconUnreleasedExtendedClasses]]]]]]].

	^super stsStatusBlockFor: widgetName
]

{ #category : 'Toolbar',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> stsSupportsToolBars [

	^StsPowerTools canUseToolBars
]

{ #category : 'StS Power Tools' }
AIRefactoryChangesBrowser >> stsUpdateStyling [

	StsPowerTools stsTextWidgetsSupportColor ifFalse: [^self].
	(Array with: leftEditor with: rightEditor) do: [:aTextWidget |
		(aTextWidget isNil or: [aTextWidget isDestroyed])
			ifFalse: [
				aTextWidget stsUpdateStylingFor: self.
				aTextWidget isDestroyed ifFalse: [aTextWidget redraw]]].
]

{ #category : 'Accessing' }
AIRefactoryChangesBrowser >> textMenu2 [
	"Answer the popup menu for the second text widget."

	textMenu2 notNil ifTrue: [^textMenu2].
	^textMenu2 := self defaultTextMenu
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> updateDiffViewLeft: leftString1 right: rightString1 [
	| lString rString |

	lString := leftString1 ifNil: [''] ifNotNil: [leftString1 asString].
	rString := rightString1 ifNil: [''] ifNotNil: [rightString1 asString].

	lString := lString copyReplaceAll: String crlf with: String lf.
	lString := lString copyReplaceAll: String cr with: String lf.

	rString := rString copyReplaceAll: String crlf with: String lf.
	rString := rString copyReplaceAll: String cr with: String lf.

	"Set strings"
	leftEditor editable: true; setString: lString.
	rightEditor editable: true; setString: rString.

	"Do the comparison and apply marker styling"
	self initializeComparer.
	self highlightAllDifferences.
	
	"Make editors read-only"
	leftEditor editable: false.
	rightEditor editable: false
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIRefactoryChangesBrowser >> widgetForTextMenu [

	"Private - Answer the text widget which receives the generic edit
	 menu commands or nil if there is no such widget.  This is the
	 default text widget."
	
	^ leftEditor
]
