"
I find the files of the repository that are not code: the official tests in `tests`, the data in `data`, and the pages of the documentation.

I look in the repositories this package was loaded from, on disk or by Iceberg. When the files are elsewhere, say where the repository is:

```smalltalk
HTML5Repository directory: 'path/to/pharo-html5' asFileReference
```

I signal an error when I find nothing: a test without its files must not pass.
"
Class {
	#name : 'HTML5Repository',
	#superclass : 'Object',
	#classInstVars : [
		'directory'
	],
	#category : 'HTML5-Tests-Support',
	#package : 'HTML5-Tests',
	#tag : 'Support'
}

{ #category : 'accessing' }
HTML5Repository class >> contentsAt: aPath [
	"The files are in UTF-8."

	^ (self fileAt: aPath) readStreamEncoded: 'utf-8' do: [ :stream | stream upToEnd ]
]

{ #category : 'accessing' }
HTML5Repository class >> directory [

	^ directory ifNil: [ directory := self findDirectory ]
]

{ #category : 'accessing' }
HTML5Repository class >> directory: aFileReference [

	directory := aFileReference
]

{ #category : 'accessing' }
HTML5Repository class >> fileAt: aPath [
	"The path is that from the directory of the repository, with slashes."

	| file |
	file := self directory / aPath.
	file exists ifFalse: [ ^ self error: 'There is no file ' , file fullName ].
	^ file
]

{ #category : 'private' }
HTML5Repository class >> findDirectory [

	self sourceDirectories do: [ :each |
			{
				each.
				each parent } do: [ :root | (root / 'data' / 'entities.json') exists ifTrue: [ ^ root ] ] ].
	^ self error: 'No repository of this package has the test files. Give it to HTML5Repository class>>directory:.'
]

{ #category : 'private' }
HTML5Repository class >> sourceDirectories [
	"Answer the directories this package may have been loaded from: those of its Monticello repositories, then those of Iceberg."

	| repositories |
	repositories := self package mcWorkingCopy repositoryGroup repositories select: [ :each | each isKindOf: MCDirectoryRepository ].
	^ (repositories collect: [ :each | each directory asFileReference ]) , (IceRepository registry
		   select: [ :each | each location isNotNil and: [ each includesPackageNamed: self package name ] ]
		   thenCollect: [ :each | each location asFileReference ])
]
