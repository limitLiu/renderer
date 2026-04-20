pub const SDL = struct {
    pub const INIT_VIDEO: u32 = 0x0000_0020;
    pub const WINDOWPOS_CENTERED: c_int = 0x2FFF_0000;

    pub const EventType = enum(u32) {
        FIRSTEVENT = 0,
        QUIT = 0x100,
        KEYDOWN = 0x300,
        _,
    };

    pub const WindowFlags = enum(u32) {
        WINDOW_FULLSCREEN = 0x00000001,
        WINDOW_OPENGL = 0x00000002,
        WINDOW_SHOWN = 0x00000004,
        WINDOW_BORDERLESS = 0x00000010,
    };

    pub const Window = opaque {};
    pub const Renderer = opaque {};

    pub const CommonEvent = extern struct {
        type: u32,
        timestamp: u32,
    };

    pub const KeyCode = enum(i32) {
        UNKNOWN = 0,
        RETURN = '\r',
        ESCAPE = '\x1B',
        // BACKSPACE = '\b',
        TAB = '\t',
        SPACE = ' ',
        _,
    };

    pub const Keysym = extern struct {
        scancode: u32,
        sym: KeyCode,
        mod: u16,
        unused: u32,
    };

    pub const KeyboardEvent = extern struct {
        type: EventType,
        timestamp: u32,
        windowID: u32,
        state: u8,
        repeat: u8,
        padding2: u8,
        padding3: u8,
        keysym: Keysym,
    };

    pub const Event = extern union {
        type: EventType,
        common: CommonEvent,
        key: KeyboardEvent,
        padding: [56]u8,
    };

    extern fn SDL_Init(flags: u32) c_int;
    extern fn SDL_Quit() void;
    extern fn SDL_CreateWindow(
        title: [*:0]const u8,
        x: c_int,
        y: c_int,
        w: c_int,
        h: c_int,
        flags: u32,
    ) ?*Window;
    extern fn SDL_DestroyWindow(window: ?*Window) void;
    extern fn SDL_DestroyRenderer(renderer: ?*Renderer) void;
    extern fn SDL_GetError() [*:0]const u8;
    extern fn SDL_PollEvent(event: *Event) c_int;
    extern fn SDL_Delay(ms: u32) void;
    extern fn SDL_SetWindowFullscreen(window: ?*Window, flags: u32) c_int;
    extern fn SDL_RenderSetLogicalSize(renderer: ?*Renderer, w: c_int, h: c_int) c_int;
    extern fn SDL_CreateRenderer(window: ?*Window, index: c_int, flags: u32) ?*Renderer;
    extern fn SDL_GetTicks() u32;

    pub const init = SDL_Init;
    pub fn createWindow(title: [*:0]const u8, x: c_int, y: c_int, w: c_int, h: c_int, flags: WindowFlags) ?*Window {
        return SDL_CreateWindow(title, x, y, w, h, @intFromEnum(flags));
    }
    pub const quit = SDL_Quit;
    pub const destroyWindow = SDL_DestroyWindow;
    pub const destroyRenderer = SDL_DestroyRenderer;

    pub const delay = SDL_Delay;
    pub const getError = SDL_GetError;
    pub const getTicks = SDL_GetTicks;

    pub fn pollEvent(event: *Event) bool {
        return SDL_PollEvent(event) != 0;
    }
    pub fn setWindowFullscreen(window: ?*Window, flags: WindowFlags) c_int {
        return SDL_SetWindowFullscreen(window, @intFromEnum(flags));
    }

    pub const createRenderer = SDL_CreateRenderer;
    pub const renderSetLogicalSize = SDL_RenderSetLogicalSize;
};
