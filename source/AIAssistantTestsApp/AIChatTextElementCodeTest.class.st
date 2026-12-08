Class {
	#name : 'AIChatTextElementCodeTest',
	#superclass : 'TestCase',
	#category : 'AIAssistantTestsApp'
}

{ #category : 'Testing' }
AIChatTextElementCodeTest >> testReferencedClass [

	| element |
	element := AIChatTextElementCode code: 'OrderedCollection'.
	self assert: element referencesClass.
	self assert: element referencedClass equals: OrderedCollection.

	element := AIChatTextElementCode code: 'OrderedCollection class'.
	self assert: element referencesClass.
	self assert: element referencedClass equals: OrderedCollection class.

	element := AIChatTextElementCode code: 'OrderedCollection' asUnicodeString.
	self assert: element referencesClass.
	self assert: element referencedClass equals: OrderedCollection.

	element := AIChatTextElementCode code: 'OrderedCollection class' asUnicodeString.
	self assert: element referencesClass.
	self assert: element referencedClass equals: OrderedCollection class.

	#('' 'orderedCollection' 'NonExistentClass' 'NonExistentClass class' 'OrderedCollection>>#add:' ' class') do: [ :each |
		element := AIChatTextElementCode code: each.
		self deny: element referencesClass.
		self assert: element referencedClass isNil ]
]

{ #category : 'Testing' }
AIChatTextElementCodeTest >> testReferencedMethod [

	| element |
	"Without leading #"
	element := AIChatTextElementCode code: 'OrderedCollection>>add:'.
	self assert: element referencesMethod.
	self assert: element referencedMethod equals: (OrderedCollection compiledMethodAt: #add:).

	"With leading # (standard Smalltalk method signature)"
	element := AIChatTextElementCode code: 'OrderedCollection>>#add:'.
	self assert: element referencesMethod.
	self assert: element referencedMethod equals: (OrderedCollection compiledMethodAt: #add:).

	"With spaces around >>"
	element := AIChatTextElementCode code: 'OrderedCollection >> #add:'.
	self assert: element referencesMethod.
	self assert: element referencedMethod equals: (OrderedCollection compiledMethodAt: #add:).

	"Binary selector >>"
	element := AIChatTextElementCode code: 'Behavior>>#>>'.
	self assert: element referencesMethod.
	self assert: element referencedMethod equals: (Behavior compiledMethodAt: #>>).

	element := AIChatTextElementCode code: 'Behavior>>>>'.
	self assert: element referencesMethod.
	self assert: element referencedMethod equals: (Behavior compiledMethodAt: #>>).

	"Class-side methods"
	element := AIChatTextElementCode code: 'OrderedCollection class>>#new:'.
	self assert: element referencesMethod.
	self assert: element referencedMethod equals: (OrderedCollection class compiledMethodAt: #new:).

	"UnicodeString input"
	element := AIChatTextElementCode code: 'OrderedCollection>>#add:' asUnicodeString.
	self assert: element referencesMethod.
	self assert: element referencedMethod equals: (OrderedCollection compiledMethodAt: #add:).

	"Invalid or nonexistent method signatures"
	#('' 'OrderedCollection' '>>add:' 'OrderedCollection>>' 'OrderedCollection>>#' 'OrderedCollection>>#''''' 'NonExistentClass>>#foo' 'OrderedCollection>>#nonExistentMethod:') do: [ :each |
		element := AIChatTextElementCode code: each.
		self deny: element referencesMethod.
		self assert: element referencedMethod isNil ].

	"Non-single-byte Unicode characters should safely return nil without raising errors"
	element := AIChatTextElementCode code: ('OrderedCollection>>#' , (UnicodeString value: #(16r1F440))).
	self deny: element referencesMethod.
	self assert: element referencedMethod isNil.

	element := AIChatTextElementCode code: ((UnicodeString value: #(16r1F440)) , '>>#add:').
	self deny: element referencesMethod.
	self assert: element referencedMethod isNil
]
