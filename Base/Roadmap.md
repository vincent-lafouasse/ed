# Roadmap

## need

- [ ] Array
  - [x] foldl
  - [x] foldr
  - [x] find?
  - [ ] binarySearch (deferred)
  - [ ] theorem: what binarySearch finds is a match, and none means there is no match (deferred)
- [ ] ByteSlice
  - [ ] back?
  - [ ] size_take
  - [ ] size_drop
  - [ ] dropWhile
  - [ ] dropEndWhile
  - [ ] foldl
  - [ ] find?
  - [ ] any
  - [ ] coTraverse
  - theorems: size_take and size_drop are enough

## for fun

- [ ] Stack
  - [ ] push
  - [ ] pop
  - [ ] peek
  - [ ] theorem: pop undoes push
- [ ] Queue
  - [ ] enqueue
  - [ ] dequeue
  - [ ] theorem: elements come out in the order they went in
- [ ] SearchTree
  - [ ] find?
  - [ ] insert
  - [ ] erase
  - [ ] toList
  - [ ] theorem: insert and erase keep the tree ordered
  - [ ] theorem: find? after insert
  - [ ] theorem: find? after erase
- [ ] Trie
  - [ ] find?
  - [ ] insert
  - [ ] theorem: find? after insert
- [ ] Zipper
  - [ ] left
  - [ ] right
  - [ ] insert
  - [ ] erase
  - [ ] theorem: left and right undo each other
  - [ ] theorem: moving does not change the contents
- [ ] GapBuffer
  - [ ] left
  - [ ] right
  - [ ] insert
  - [ ] erase
  - [ ] theorem: moving does not change the contents
  - [ ] theorem: insert and erase change the contents only at the gap
- [ ] Stream
  - [ ] take
  - [ ] find?
  - theorems: none needed

## i like pain

- [ ] RingBuffer
  - [ ] pushBack
  - [ ] pushFront
  - [ ] popBack
  - [ ] popFront
  - [ ] theorem: each pop undoes the push on the same side
- [ ] Heap
  - [ ] insert
  - [ ] min?
  - [ ] popMin
  - [ ] theorem: insert and popMin keep the heap ordered
  - [ ] theorem: insert and popMin neither lose nor invent elements
  - [ ] theorem: min? is below every element
- [ ] HashMap
  - [ ] find?
  - [ ] insert
  - [ ] erase
  - [ ] theorem: find? after insert
  - [ ] theorem: find? after erase
- [ ] String
  - [ ] foldl
  - theorems: none needed
- [ ] UnionFind
  - [ ] find
  - [ ] union
  - [ ] theorem: find gives the same answer for two elements exactly when they were joined

## if i'm ever bored

- [ ] Array
  - [ ] map
  - [ ] any
  - [ ] all
  - [ ] theorem: foldl and foldr agree with the ones on List
  - [ ] theorem: find? returns a match, and none means there is no match
  - [ ] theorem: map keeps the size
- [ ] Subarray
  - [ ] size
  - [ ] take
  - [ ] drop
  - [ ] foldl
  - [ ] find?
  - [ ] dropWhile
  - [ ] dropEndWhile
- [ ] String
  - [ ] find?
  - [ ] map
  - [ ] theorem: foldl agrees with the one on List Char
- [ ] ByteSlice
  - [ ] theorem: dropWhile and dropEndWhile stop at the first byte that fails the test
- [ ] SearchTree
  - [ ] theorem: toList is sorted
- [ ] Heap
  - [ ] theorem: popping everything gives a sorted list
- [ ] Stream
  - [ ] theorem: take gives at most n elements
