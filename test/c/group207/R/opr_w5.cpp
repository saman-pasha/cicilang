void *operator new(int);
int *operator new[](unsigned long);
void operator delete(int *);
int operator delete[](void *);
void *operator new(unsigned long = 5);
void operator delete(void *, int = 0);
namespace n { void *operator new(unsigned long); void operator delete(void *); }
static void *operator new(unsigned long, char);
int *operator new(unsigned long, long);
