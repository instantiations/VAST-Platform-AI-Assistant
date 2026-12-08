Extension {
	#name : 'RefactoryChange'
}

{ #category : 'instance creation' }
RefactoryChange class >> fromSavedJSON: jsonObject [

	| type |

	type := jsonObject at: 'type'.
	{ AIAddClassChange. AIAddMethodChange. RemoveClassChange. AIRemoveMethodChange } do: [ :subclass |
		subclass savedJSONType = type ifTrue: [
			^ subclass fromSavedJSON: jsonObject ] ].
	Error signal: ('Unrecognized type of code change: %1' bindWith: type printString)
]
