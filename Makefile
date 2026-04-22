# 如果你在使用nano, 请按下Alt+O使缩进变为制表符


SRC_DIR = ./src
BUILD_DIR = ./build
TARGET = $(BUILD_DIR)/StoneStorer.out

CC = gcc
CFLAGS = -Wall

# ./src/*.c
# 将src下的所有.c文件列出作为变量SRCS的值
SRCS = $(shell find $(SRC_DIR) -name '*.c')

# 将src下的所有.c文件各编译为.o文件，使用patsubst进行模式替换
# patsubst的作用相当于把".c"替换为".o"
# ./src/*.c -> ./build/*.o
OBJS = $(patsubst $(SRC_DIR)/%.c,$(BUILD_DIR)/%.o,$(SRCS))

# ./src/*.c -> ./build/*.d
# 为每个.c文件执行一次 cc -MM eachCfile.c 生成其所有依赖项
# 目的是找出各.c文件包含的.h文件，当.h更新时同时编译依赖其的.c文件
DEPS = $(patsubst $(SRC_DIR)/%.c,$(BUILD_DIR)/%.d,$(SRCS))

# 默认目标：
all: $(TARGET)

# build/xyz.d 的规则由 src/xyz.c 生成：
$(BUILD_DIR)/%.d: $(SRC_DIR)/%.c
	@mkdir -p $(dir $@); \
	rm -f $@; \
	$(CC) -MM $< >$@.tmp; \
	sed 's,\($*\)\.o[ :]*,$(BUILD_DIR)/\1.o $@ : ,g' < $@.tmp > $@; \
	rm -f $@.tmp

# build/xyz.o 的规则由 src/xyz.c 生成：
$(BUILD_DIR)/%.o: $(SRC_DIR)/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c -o $@ $<

# 链接
$(TARGET): $(OBJS)
	@echo "building $@..."
	@mkdir -p $(dir $@)
	$(CC) -o $(TARGET) $(OBJS)

# 清理 build 目录：
clean:
	@echo "clean..."
	rm -rf $(BUILD_DIR)

# 引入所有 .d 文件：
-include $(DEPS)

