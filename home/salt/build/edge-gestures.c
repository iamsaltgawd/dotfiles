// touchpad edge gestures, ASUS Vivobook 16 Flip (ASCP1201 093A:3017)
//   top strip   (horizontal) -> brightness down / up
//   right strip (vertical)   -> volume down / up
// build: gcc -O2 -Wall -o edge-gestures edge-gestures.c

#include <dirent.h>
#include <fcntl.h>
#include <linux/input.h>
#include <linux/uinput.h>
#include <stdio.h>
#include <string.h>
#include <sys/ioctl.h>
#include <unistd.h>

#define DEVICE_NAME "ASCP1201:00 093A:3017 Touchpad"

// touchpad range: X 0..4645, Y 0..3023, 31 units/mm
#define TOP_BAND     155   // gesture must START with Y < 250  (~8 mm)
#define RIGHT_BAND   4490  // gesture must START with X > 4400 (~8 mm)
#define TOP_ESCAPE   600   // cancel top gesture if finger drifts below this Y
#define RIGHT_ESCAPE 4000  // cancel right gesture if finger drifts left of this X
#define STEP_TOP     150  
#define STEP_RIGHT   120   

#define MAX_SLOTS 10
enum { ZONE_NONE, ZONE_TOP, ZONE_RIGHT };

static int find_device(void)
{
    DIR *d = opendir("/dev/input");
    if (!d)
        return -1;

    struct dirent *de;
    char path[512], name[256];
    while ((de = readdir(d))) {
        if (strncmp(de->d_name, "event", 5))
            continue;
        snprintf(path, sizeof path, "/dev/input/%s", de->d_name);
        int fd = open(path, O_RDONLY);
        if (fd < 0)
            continue;
        memset(name, 0, sizeof name);
        if (ioctl(fd, EVIOCGNAME(sizeof name - 1), name) >= 0 &&
            !strcmp(name, DEVICE_NAME)) {
            closedir(d);
            fprintf(stderr, "edge-gestures: listening on %s\n", path);
            return fd;
        }
        close(fd);
    }
    closedir(d);
    return -1;
}

static int setup_uinput(void)
{
    int fd = open("/dev/uinput", O_WRONLY | O_NONBLOCK);
    if (fd < 0)
        return -1;

    int keys[] = { KEY_VOLUMEUP, KEY_VOLUMEDOWN, KEY_BRIGHTNESSUP, KEY_BRIGHTNESSDOWN };
    ioctl(fd, UI_SET_EVBIT, EV_KEY);
    for (size_t i = 0; i < sizeof keys / sizeof keys[0]; i++)
        ioctl(fd, UI_SET_KEYBIT, keys[i]);

    struct uinput_setup us = { 0 };
    us.id.bustype = BUS_VIRTUAL;
    us.id.vendor  = 0x1209;
    us.id.product = 0x0001;
    strcpy(us.name, "edge-gestures");

    if (ioctl(fd, UI_DEV_SETUP, &us) < 0 || ioctl(fd, UI_DEV_CREATE) < 0) {
        close(fd);
        return -1;
    }
    return fd;
}

static void emit(int fd, int type, int code, int value)
{
    struct input_event ie = { 0 };
    ie.type  = type;
    ie.code  = code;
    ie.value = value;
    if (write(fd, &ie, sizeof ie) < 0)
        perror("edge-gestures: write");
}

static void tap(int fd, int key)
{
    emit(fd, EV_KEY, key, 1);
    emit(fd, EV_SYN, SYN_REPORT, 0);
    emit(fd, EV_KEY, key, 0);
    emit(fd, EV_SYN, SYN_REPORT, 0);
}

int main(void)
{
    int in = find_device();
    if (in < 0) {
        fprintf(stderr, "edge-gestures: device not found: %s\n", DEVICE_NAME);
        return 1;
    }
    int ui = setup_uinput();
    if (ui < 0) {
        perror("edge-gestures: uinput");
        return 1;
    }

    int slot = 0, x[MAX_SLOTS] = { 0 }, y[MAX_SLOTS] = { 0 }, down[MAX_SLOTS] = { 0 };
    int new_touch = 0, blocked = 0, zone = ZONE_NONE, anchor = 0;
    struct input_event ev;

    while (read(in, &ev, sizeof ev) == (ssize_t)sizeof ev) {
        if (ev.type == EV_ABS) {
            switch (ev.code) {
            case ABS_MT_SLOT:
                slot = (ev.value >= 0 && ev.value < MAX_SLOTS) ? ev.value : 0;
                break;
            case ABS_MT_TRACKING_ID:
                if (ev.value < 0) {
                    down[slot] = 0;
                } else {
                    down[slot] = 1;
                    new_touch = 1;
                }
                break;
            case ABS_MT_POSITION_X: x[slot] = ev.value; break;
            case ABS_MT_POSITION_Y: y[slot] = ev.value; break;
            }
            continue;
        }

        if (ev.type == EV_SYN && ev.code == SYN_DROPPED) {
            memset(down, 0, sizeof down);
            zone = ZONE_NONE;
            blocked = 1;
            continue;
        }
        if (ev.type != EV_SYN || ev.code != SYN_REPORT)
            continue;

        int n = 0, s = 0;
        for (int i = 0; i < MAX_SLOTS; i++)
            if (down[i]) { n++; s = i; }

        if (n == 0) {
            zone = ZONE_NONE;
            blocked = 0;
        } else if (n > 1) {
            zone = ZONE_NONE;
            blocked = 1;
        } else if (!blocked) {
            int cx = x[s], cy = y[s];

            if (new_touch) {
                if (cy < TOP_BAND)        { zone = ZONE_TOP;   anchor = cx; }
                else if (cx > RIGHT_BAND) { zone = ZONE_RIGHT; anchor = cy; }
                else                        zone = ZONE_NONE;
            } else if (zone == ZONE_TOP) {
                if (cy > TOP_ESCAPE) {
                    zone = ZONE_NONE;
                } else {
                    while (cx - anchor >= STEP_TOP) { tap(ui, KEY_BRIGHTNESSUP);   anchor += STEP_TOP; }
                    while (anchor - cx >= STEP_TOP) { tap(ui, KEY_BRIGHTNESSDOWN); anchor -= STEP_TOP; }
                }
            } else if (zone == ZONE_RIGHT) {
                if (cx < RIGHT_ESCAPE) {
                    zone = ZONE_NONE;
                } else {
                    while (anchor - cy >= STEP_RIGHT) { tap(ui, KEY_VOLUMEUP);   anchor -= STEP_RIGHT; }
                    while (cy - anchor >= STEP_RIGHT) { tap(ui, KEY_VOLUMEDOWN); anchor += STEP_RIGHT; }
                }
            }
        }
        new_touch = 0;
    }

    perror("edge-gestures: read");
    ioctl(ui, UI_DEV_DESTROY);
    close(ui);
    close(in);
    return 1;
}
