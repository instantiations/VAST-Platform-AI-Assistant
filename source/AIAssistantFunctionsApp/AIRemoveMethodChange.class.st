Class {
	#name : 'AIRemoveMethodChange',
	#superclass : 'RemoveMethodChange',
	#instVars : [
		'application'
	],
	#category : 'AIAssistantFunctionsApp'
}

{ #category : 'instance creation' }
AIRemoveMethodChange class >> remove: aSymbol from: aClass application: anApplication [

	^ self remove: aSymbol
		fromNamed: (aClass isMetaclass ifTrue: [ aClass primaryInstance name ] ifFalse: [ aClass name ])
		meta: aClass isMetaclass
		application: anApplication
]

{ #category : 'instance creation' }
AIRemoveMethodChange class >> remove: selector fromNamed: className meta: isMeta application: application [

	^ self new
		changeClassName: className;
		isMeta: isMeta;
		selector: selector;
		application: application;
		yourself
]

{ #category : 'accessing' }
AIRemoveMethodChange >> application [
	^application
]

{ #category : 'accessing' }
AIRemoveMethodChange >> application: anApplication [
	application := anApplication
]

{ #category : 'accessing' }
AIRemoveMethodChange >> isMeta: aBoolean [

	isMeta := aBoolean
]

{ #category : 'accessing' }
AIRemoveMethodChange >> isMethodChange [
	^true
]
