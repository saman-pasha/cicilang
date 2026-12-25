#include <string.h>
#include <arpa/inet.h>
#include <sys/time.h>
#include <fcntl.h>
#include <pthread.h>
#include <sys/stat.h>
struct q { int z; };
void f(char *s, struct q q, struct q *p) { strcasecmp(3, s); htons(s); htonl(q); select(1, p, 0, 0, 0); open(3, 0); fcntl(s); stat(s, p); fstat(s, p); chmod(1, 2); pthread_create(1, 0, 0, 0); pthread_join(p, 0); gettimeofday(s, 0); index(s, s); bzero(1, 2); strsep(s, s); }
