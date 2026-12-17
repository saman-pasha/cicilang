/* A header read preprocessed -- an item in each arm -- whose table defines a macro (1.6.166): lk_use.h names it */
#ifndef LK_CFG_H
#define LK_CFG_H
#ifdef __LP64__
#define LK_CFG_N 5
typedef long lk_cfg_word_t;
#else
#define LK_CFG_N 3
typedef int lk_cfg_word_t;
#endif
#endif
