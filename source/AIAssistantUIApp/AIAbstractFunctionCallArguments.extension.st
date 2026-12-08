Extension {
	#name : 'AIAbstractFunctionCallArguments'
}

{ #category : 'Instantiation' }
AIAbstractFunctionCallArguments class >> fromSavedJSON: jsonObject [

	| type |

	type := jsonObject at: 'type'.
	self subclasses do: [ :subclass |
		subclass savedJSONType = type ifTrue: [
			^ subclass fromSavedJSON: jsonObject ] ].
	Error signal: ('Unrecognized type of function call arguments: %1' bindWith: type printString)
]

{ #category : 'Accessing' }
AIAbstractFunctionCallArguments class >> savedJSONType [

	self subclassResponsibility
]

{ #category : 'Saving' }
AIAbstractFunctionCallArguments >> savedJSON [

	self subclassResponsibility
]
