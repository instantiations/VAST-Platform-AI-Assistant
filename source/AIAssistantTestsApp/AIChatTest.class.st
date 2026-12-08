Class {
	#name : 'AIChatTest',
	#superclass : 'TestCase',
	#category : 'AIAssistantTestsApp'
}

{ #category : 'Not categorized' }
AIChatTest class >> resources [

	^ super resources , { AIServerTestResource }
]

{ #category : 'Not categorized' }
AIChatTest class >> testModels [

	^{
		AIModelGoogleGeminiAPI
			name: 'testmodelGeminiAPI'
			label: 'Gemini Test Model'
			provider: (
				AIModelProviderTestGoogleGeminiAPI
					createNamed: 'Responses Test Provider'
					baseUrl: 'http://localhost:9988/?test=MockGeminiAPI').
		AIModelOpenAIResponsesAPI
			name: 'testmodelResponses'
			label: 'Responses Test Model'
			provider: (
				AIModelProviderOpenAIResponsesAPI
					createNamed: 'Responses Test Provider'
					baseUrl: 'http://localhost:9988/?test=MockResponsesAPI') } 
]

{ #category : 'Not categorized' }
AIChatTest >> responseObjectResponseCompleted [

	^ EsOrderedDictionary with: 'type' -> 'response.completed'
		with: 'response' -> (EsOrderedDictionary with: 'usage' -> (EsOrderedDictionary with: 'input_tokens' -> 0 with: 'total_tokens' -> 0))
]

{ #category : 'Not categorized' }
AIChatTest >> setUp [

	super setUp.
	AIServerTestResource current reset.
]

{ #category : 'Not categorized' }
AIChatTest >> test [

	| helloString |

	helloString := UnicodeString escaped: 'Hello! \u{1F604}'.
	AIServerTestResource current responseObjectsGeminiAPI: {
		EsOrderedDictionary with: 'candidates' -> {
			EsOrderedDictionary with: 'content' ->
				(EsOrderedDictionary
					with: 'role' -> 'model'
					with: 'parts' -> {
						EsOrderedDictionary with: 'text' -> helloString }) } }.
	AIServerTestResource current responseObjectsResponsesAPI: {
		EsOrderedDictionary with: 'type' -> 'response.output_text.delta' with: 'item_id' -> 'msg_1' with: 'delta' -> helloString.
		self responseObjectResponseCompleted }.

	self class testModels do: [ :model |
		| chat |
		chat := AITestChat systemInstruction: 'You are an AI assistant' model: model.
		chat sendUserMessage: 'Hi!'.
		self waitForChatGeneration: chat.
		self assert: chat userMessages size equals: 1.
		self assert: chat userMessages first generatedContents size equals: 1.
		self assert: chat userMessages first generatedContents first modelContentParts size equals: 1.
		self assert: chat userMessages first generatedContents first modelContentParts first string equals: helloString ]
]

{ #category : 'Not categorized' }
AIChatTest >> testFunctionCall [

	| functionName functionArguments messageString |

	functionName := 'testfunction'.
	functionArguments := EsOrderedDictionary with: 'testparameter1' -> 'testargument1' with: 'testparameter2' -> 'testargument2'.
	messageString := 'I called the function'.
	AIServerTestResource current responseObjectsSequenceGeminiAPI: {
		{
			EsOrderedDictionary with: 'candidates' -> {
				EsOrderedDictionary with: 'content' ->
					(EsOrderedDictionary
						with: 'role' -> 'model'
						with: 'parts' -> {
							EsOrderedDictionary with: 'functionCall' -> (EsOrderedDictionary with: 'name' -> functionName with: 'args' -> functionArguments) }) } }.
		{
			EsOrderedDictionary with: 'candidates' -> {
				EsOrderedDictionary with: 'content' ->
					(EsOrderedDictionary
						with: 'role' -> 'model'
						with: 'parts' -> {
							EsOrderedDictionary with: 'text' -> messageString }) } } }.
	AIServerTestResource current responseObjectsSequenceResponsesAPI: {
		{
			EsOrderedDictionary with: 'type' -> 'response.output_item.done'
				with: 'item' -> (EsOrderedDictionary with: 'id' -> 'fc_1' with: 'type' -> 'function_call' with: 'call_id' -> 'call_1'
					with: 'name' -> functionName with: 'arguments' -> (NeoJSONWriter toString: functionArguments)).
			self responseObjectResponseCompleted }.
		{
			EsOrderedDictionary with: 'type' -> 'response.output_text.delta' with: 'item_id' -> 'msg_1' with: 'delta' -> messageString.
			self responseObjectResponseCompleted } }.

	self class testModels do: [ :model |
		| chat |
		chat := AITestChat systemInstruction: 'You are an AI assistant' model: model.
		chat sendUserMessage: 'Call a function'.
		self waitForChatGeneration: chat.
		self assert: chat userMessages size equals: 1.
		self assert: chat userMessages first generatedContents size equals: 2.
		self assert: chat userMessages first generatedContents first modelContentParts size equals: 1.
		self assert: chat userMessages first generatedContents first modelContentParts first name equals: functionName.
		self assert: chat userMessages first generatedContents first modelContentParts first arguments jsonObject equals: functionArguments.
		self assert: chat userMessages first generatedContents second modelContentParts size equals: 1.
		self assert: chat userMessages first generatedContents second modelContentParts first string equals: messageString ].
]

{ #category : 'Not categorized' }
AIChatTest >> testFunctionCallWithInvalidArguments [

	| functionName messageString |

	functionName := AIFunctionsSet current functions first name.
	messageString := 'I called the function'.
	AIServerTestResource current responseObjectsSequenceGeminiAPI: {
		{
			EsOrderedDictionary with: 'candidates' -> {
				EsOrderedDictionary with: 'content' ->
					(EsOrderedDictionary
						with: 'role' -> 'model'
						with: 'parts' -> {
							EsOrderedDictionary with: 'functionCall' -> (EsOrderedDictionary with: 'name' -> functionName with: 'args' -> (EsOrderedDictionary with: 'invalidparameter' -> 'testargument')) }) } }.
		{
			EsOrderedDictionary with: 'candidates' -> {
				EsOrderedDictionary with: 'content' ->
					(EsOrderedDictionary
						with: 'role' -> 'model'
						with: 'parts' -> {
							EsOrderedDictionary with: 'text' -> messageString }) } } }.
	AIServerTestResource current responseObjectsSequenceResponsesAPI: {
		{
			EsOrderedDictionary with: 'type' -> 'response.output_item.done'
				with: 'item' -> (EsOrderedDictionary with: 'id' -> 'fc_1' with: 'type' -> 'function_call' with: 'call_id' -> 'call_1'
					with: 'name' -> functionName with: 'arguments' -> '{invalid json}').
			self responseObjectResponseCompleted }.
		{
			EsOrderedDictionary with: 'type' -> 'response.output_text.delta' with: 'item_id' -> 'msg_1' with: 'delta' -> messageString.
			self responseObjectResponseCompleted } }.

	self class testModels with: #('The function does not have a parameter "invalidparameter"' 'The given arguments are not a valid JSON object') do: [ :model :errorMessage |
		| chat |
		chat := AITestChat systemInstruction: 'You are an AI assistant' model: model.
		chat sendUserMessage: 'Call a function'.
		self waitForChatGeneration: chat.
		self assert: chat userMessages size equals: 1.
		self assert: chat userMessages first generatedContents size equals: 2.
		self assert: chat userMessages first generatedContents first modelContentParts size equals: 1.
		self assert: chat userMessages first generatedContents first modelContentParts first name equals: functionName.
		self assert: chat userMessages first generatedContents second modelContentParts size equals: 1.
		self assert: chat userMessages first generatedContents second modelContentParts first string equals: messageString.
		self assert: chat userMessages first generatedContents first functionResponseParts size equals: 1.
		self assert: (chat userMessages first generatedContents first functionResponseParts first response at: 'error') equals: errorMessage ].
]

{ #category : 'Not categorized' }
AIChatTest >> testRetryDelay [

	| messageString |

	messageString := 'Hello!'.
	AIServerTestResource current
		responseObjectsGeminiAPI: {
			EsOrderedDictionary with: 'candidates' -> {
				EsOrderedDictionary with: 'content' ->
					(EsOrderedDictionary
						with: 'role' -> 'model'
						with: 'parts' -> {
							EsOrderedDictionary with: 'text' -> messageString }) } };
		responseObjectsResponsesAPI: {
			EsOrderedDictionary with: 'type' -> 'response.output_text.delta' with: 'item_id' -> 'msg_1' with: 'delta' -> messageString.
			self responseObjectResponseCompleted }.

	self class testModels doWithIndex: [ :model :index |
		| rateLimitDuration startDateAndTime chat |
		rateLimitDuration := Duration seconds: 2.
		startDateAndTime := DateAndTime now.
		AIServerTestResource current rateLimitUntil: startDateAndTime + rateLimitDuration.
		chat := AITestChat systemInstruction: 'You are an AI assistant' model: model.
		chat sendUserMessage: 'Hi!'.
		self assert: chat isGenerating.
		self waitForChatRetryDelay: chat.
		self assert: DateAndTime now - startDateAndTime < (rateLimitDuration / 2).
		self assert: chat isGenerating.
		self deny: chat isActivelyGenerating.
		self waitForChatGeneration: chat.
		self assert: DateAndTime now - startDateAndTime >= rateLimitDuration.
		self deny: chat isGenerating.
		self deny: chat isActivelyGenerating.
		self assert: chat generationError isNil.
		self assert: chat userMessages size equals: 1.
		self assert: chat userMessages first generatedContents size equals: 1.
		self assert: chat userMessages first generatedContents first modelContentParts size equals: 1.
		self assert: chat userMessages first generatedContents first modelContentParts first string equals: messageString.
		self assert: AIServerTestResource current receivedRequests size equals: index * 2 ]
]

{ #category : 'Not categorized' }
AIChatTest >> testSavedJSON [

	| testModel |

	AIAbstractModel registerModel: (testModel := self class testModels first).
	[
		| chat1 functionCall1Arguments message1CodeChanges chat2 |

		chat1 := AIChat systemInstruction: 'System instruction' model: testModel
			filePaths: (OrderedCollection with: (CfsPath named: 'Sample File.txt'))
			userMessages: (OrderedCollection withAll: {
				AIChatUserMessage message: 'Message 1'
					generatedContents: (OrderedCollection with:
						(AIChatGeneratedContent
							modelContentParts: (OrderedCollection withAll: {
								AIChatGeneratedContentPartText string: 'Thought 1' thought: true thoughtSignature: 'thought-1'.
								AIChatGeneratedContentPartFunctionCall id: 'call-1' name: 'function1'
									arguments: (AIFunctionCallArgumentsJSONObject jsonObject:
										(functionCall1Arguments := EsOrderedDictionary with: 'argument1' -> 'value1' with: 'argument2' -> 2 with: 'argument3' -> (EsOrderedDictionary with: 'boolean' -> true)))
									thoughtSignature: nil.
								AIChatGeneratedContentPartText string: 'Response 1' thought: false thoughtSignature: nil })
							functionResponseParts: (OrderedCollection with:
								(AIChatGeneratedContentPartFunctionResponse id: 'call-1' name: 'function1' response: (EsOrderedDictionary with: 'result' -> true)))))
					codeChanges: (message1CodeChanges := OrderedCollection withAll: {
						AIAddClassChange definition: 'Object subclass: #TestClass instanceVariableNames: ''x'' classVariableNames: '''' poolDictionaries: ''''' application: AIAssistantTestsApp.
						AIAddMethodChange compile: 'method1 ^ ''foo''' inClassNamed: #TestClass protocols: #('Category 1') application: AIAssistantTestsApp isPrivate: true isClassSide: true.
						AIAddMethodChange compile: 'method2 ^ ''bar''' inClassNamed: #TestClass protocols: #('Category 2') application: AIAssistantTestsApp isPrivate: false isClassSide: false.
						AIRemoveMethodChange remove: #method3 fromNamed: #TestClass meta: false application: AIAssistantTestsApp.
						AIRemoveMethodChange remove: #method4 fromNamed: #TestClass meta: true application: AIAssistantTestsApp.
						RemoveClassChange removeClassName: #TestClass }).
				AIChatUserMessage message: 'Message 2'
					generatedContents: (OrderedCollection with:
						(AIChatGeneratedContent
							modelContentParts: (OrderedCollection withAll: {
								AIChatGeneratedContentPartFunctionCall id: 'call-2' name: 'function2' arguments: (AIFunctionCallArgumentsJSON json: '{"argument" :  "value"}') thoughtSignature: 'thought-2'.
								AIChatGeneratedContentPartFunctionCall id: 'call-3' name: 'function3' arguments: (AIFunctionCallArgumentsJSON json: '{"argument" :  "value"') thoughtSignature: nil })
							functionResponseParts: OrderedCollection new))
					codeChanges: OrderedCollection new })
			nextObjectHandle: 5
			nextWorkspaceHandle: 4.

		chat2 := AIChat fromSavedJSON: chat1 savedJSON.

		self assert: chat2 systemInstruction equals: 'System instruction'.
		self assert: chat2 model equals: testModel.
		self assert: chat2 filePaths equals: (OrderedCollection with: (CfsPath named: 'Sample File.txt')).
		self assert: chat2 objectRegistry nextHandle equals: 5.
		self assert: chat2 workspaceRegistry nextWorkspaceHandle equals: 4.

		self assert: chat2 userMessages size equals: 2.

		self assert: chat2 userMessages first message equals: 'Message 1'.
		self assert: chat2 userMessages first generatedContents first modelContentParts size equals: 3.
		self assert: chat2 userMessages first generatedContents first modelContentParts first string equals: 'Thought 1'.
		self assert: chat2 userMessages first generatedContents first modelContentParts first isThought.
		self assert: chat2 userMessages first generatedContents first modelContentParts first thoughtSignature equals: 'thought-1'.
		self assert: chat2 userMessages first generatedContents first modelContentParts second arguments jsonObject equals: functionCall1Arguments.
		self assert: chat2 userMessages first generatedContents first modelContentParts third string equals: 'Response 1'.
		self assert: chat2 userMessages first generatedContents first modelContentParts third isThought not.
		self assert: chat2 userMessages first generatedContents first functionResponseParts size equals: 1.
		self assert: chat2 userMessages first generatedContents first functionResponseParts first id equals: 'call-1'.
		self assert: chat2 userMessages first generatedContents first functionResponseParts first name equals: 'function1'.
		self assert: chat2 userMessages first generatedContents first functionResponseParts first response equals: (EsOrderedDictionary with: 'result' -> true).
		self assert: chat2 userMessages first codeChanges equals: message1CodeChanges.
		self assert: chat2 userMessages first codeChanges second isPrivate.
		self assert: chat2 userMessages first codeChanges second protocols equals: #('Category 1').
		self assert: chat2 userMessages first codeChanges second application equals: AIAssistantTestsApp.
		self deny: chat2 userMessages first codeChanges third isPrivate.
		self assert: chat2 userMessages first codeChanges third protocols equals: #('Category 2').
		self assert: chat2 userMessages first codeChanges third application equals: AIAssistantTestsApp.
		self assert: chat2 userMessages first codeChanges fourth application equals: AIAssistantTestsApp.
		self assert: (chat2 userMessages first codeChanges at: 5) application equals: AIAssistantTestsApp.

		self assert: chat2 userMessages second message equals: 'Message 2'.
		self assert: chat2 userMessages second generatedContents first modelContentParts first arguments json equals: '{"argument" :  "value"}'.
		self assert: chat2 userMessages second generatedContents first modelContentParts first thoughtSignature equals: 'thought-2'.
		self assert: chat2 userMessages second generatedContents first modelContentParts second arguments json equals: '{"argument" :  "value"'.
		self assert: chat2 userMessages second generatedContents first modelContentParts second arguments jsonObject isNil.

		self assert: chat2 savedJSON equals: chat1 savedJSON.

		self assert: (AIChat fromSavedJSON: (chat1 savedJSON at: 'model' put: nil; yourself)) model isNil.
		self assert: (AIChat fromSavedJSON: (chat1 savedJSON at: 'model' put: 'Other Test Model'; yourself)) model isNil.
		self should: [ AIChat fromSavedJSON: (chat1 savedJSON at: 'version' put: 2; yourself) ] raise: Error
	] ensure: [ AIAbstractModel unregisterModel: testModel ]
]

{ #category : 'Not categorized' }
AIChatTest >> testWriteFormattedOn [

	| chat |
	
	chat := AIChat systemInstruction: 'You are an AI assistant' model: self class testModels first filePaths: OrderedCollection new userMessages: (OrderedCollection withAll: {
		AIChatUserMessage message: 'Write a list' generatedContents: (OrderedCollection withAll: {
			AIChatGeneratedContent
				modelContentParts: (OrderedCollection withAll: {
					AIChatGeneratedContentPartText string: (String lf join: #('+ **Bold**' '+ \*\*Not bold**' '+ * Nested item')) thought: false thoughtSignature: nil })
				functionResponseParts: OrderedCollection new }).
		AIChatUserMessage message: 'Call a function' generatedContents: (OrderedCollection withAll: {
			AIChatGeneratedContent
				modelContentParts: (OrderedCollection withAll: {
					AIChatGeneratedContentPartText string: 'Thinking...' thought: true thoughtSignature: nil.
					AIChatGeneratedContentPartFunctionCall id: '1' name: 'testfunction' arguments: EsOrderedDictionary new thoughtSignature: nil })
				functionResponseParts: (OrderedCollection withAll: {
					AIChatGeneratedContentPartFunctionResponse id: '1' name: 'testfunction' response: Dictionary new }).
			AIChatGeneratedContent
				modelContentParts: (OrderedCollection withAll: {
					AIChatGeneratedContentPartText string: 'I called `testfunction`' thought: false thoughtSignature: nil })
				functionResponseParts: OrderedCollection new }) }).
	self assert: (String streamContents: [ :stream | chat writeFormattedOn: stream ]) equals: (CldtConstants::LineDelimiter join: #(
		'> Write a list'
		''
		'* **Bold**'
		''
		'* \*\*Not bold\*\*'
		''
		'* * Nested item'
		''
		'> Call a function'
		''
		'I called `testfunction`'
		'')).
]

{ #category : 'Not categorized' }
AIChatTest >> waitForChatGeneration: chat [

	self waitUntil: [ chat isGenerating not ] forChat: chat.
	chat terminateGeneration.
]

{ #category : 'Not categorized' }
AIChatTest >> waitForChatRetryDelay: chat [

	self waitUntil: [ chat isActivelyGenerating not ] forChat: chat
]

{ #category : 'Not categorized' }
AIChatTest >> waitUntil: aBlock forChat: chat [

	500 timesRepeat: [
		aBlock value ifTrue: [ ^ self ].
		(Delay forMilliseconds: 10) wait.
		[ CwAppContext default readAndDispatch ] whileTrue ].
	chat terminateGeneration.
	Error signal: 'Timed out while waiting for chat generation'
]
