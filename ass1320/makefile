CC = gcc
CFLAGS = -Wall -Wextra -O2 -g
LDFLAGS = -lm

TARGET = kmeans
SRCS = main.c kmeans.c
OBJS = $(SRCS:.c=.o)

.PHONY: all clean test memcheck debug

all: $(TARGET)

$(TARGET): $(OBJS)
	$(CC) $(OBJS) -o $(TARGET) $(LDFLAGS)

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -f $(OBJS) $(TARGET) kmeans.output.txt

memcheck: $(TARGET)
	valgrind --leak-check=full ./$(TARGET)

debug: $(TARGET)
	gdb ./$(TARGET)

test: $(TARGET)
	./$(TARGET)