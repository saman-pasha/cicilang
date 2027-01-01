// the note of what asked an instance is each file's of a command, the one before it had the same (1.6.214)
template <class T> struct B { static T w; };
template <class T> T B<T>::w = "a";
int other() { return B<int>::w; }
