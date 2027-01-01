#include <stdio.h>
#pragma pack(push, 1)
#include <sys/stat.h>
#include <dirent.h>
#include <pwd.h>
#include <netinet/in.h>
#include <termios.h>
#include <sys/ipc.h>
#include <sys/msg.h>
#include <semaphore.h>
#pragma pack(pop)
int main(void) {
  printf("%zu %zu %zu %zu %zu %zu %zu\n", sizeof(struct stat), sizeof(struct dirent), sizeof(struct passwd), sizeof(struct sockaddr_in), sizeof(struct termios), sizeof(struct msqid_ds), sizeof(sem_t));
  return 0;
}
