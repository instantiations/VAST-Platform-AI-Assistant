Extension {
	#name : 'AIAbstractChatGeneratedContentPart'
}

{ #category : 'Not categorized' }
AIAbstractChatGeneratedContentPart class >> checkJSONObject: jsonObject hasNoOtherAttributesBesides: expectedAttributes [

	^ (jsonObject keys difference: expectedAttributes) ifNotEmpty: [ :otherAttributes |
		Error signal: ('Cannot instantiate %1 from JSON object with attributes: %2' bindWith: self class name with: (otherAttributes sorted joinUsing: ', ')) ]
]

{ #category : 'Not categorized' }
AIAbstractChatGeneratedContentPart class >> fromContentPartJSON: jsonObject [

	self subclasses do: [ :subclass |
		jsonObject at: subclass contentPartJSONType ifPresent: [ :jsonValue |
			^ subclass fromContentPartJSON: jsonObject ] ].
	Error signal: 'Unrecognized type of content part'
]

{ #category : 'Not categorized' }
AIAbstractChatGeneratedContentPart >> contentPartJSON [

	self subclassResponsibility
]
