const std = @import("std");
const SDL = @import("sdl").SDL;

const width: c_int = 960;
const height: c_int = 544;
const FPS: f32 = 60.0;
const MILLION_SECS_PER_FRAME: f32 = 1000.0 / FPS;

pub const Game = struct {
    isRunning: bool,
    window: ?*SDL.Window,
    context: ?*SDL.Renderer,
    millionSecsPreviousFrame: f32,

    pub fn init(isRunning: bool) Game {
        return Game{ .isRunning = isRunning, .window = null, .context = null, .millionSecsPreviousFrame = 0.0 };
    }

    pub fn initialize(self: *Game) !void {
        if (SDL.init(SDL.INIT_VIDEO) != 0) {
            std.log.err("SDL_Init failed: {s}", .{SDL.getError()});
            return error.SdlInitFailed;
        }
        errdefer SDL.quit();

        const window = SDL.createWindow(
            "Renderer",
            SDL.WINDOWPOS_CENTERED,
            SDL.WINDOWPOS_CENTERED,
            width,
            height,
            SDL.WindowFlags.WINDOW_BORDERLESS,
        );

        if (window == null) {
            std.log.err("SDL_CreateWindow failed: {s}", .{SDL.getError()});
            return error.SdlCreateWindowFailed;
        }
        self.window = window;
        errdefer SDL.destroyWindow(window);

        const context = SDL.createRenderer(window, -1, 0);
        if (context == null) {
            std.log.err("SDL_CreateRenderer failed: {s}", .{SDL.getError()});
            return error.SdlCreateRendererFailed;
        }
        self.context = context;
        errdefer SDL.destroyRenderer(context);

        if (SDL.setWindowFullscreen(window, SDL.WindowFlags.WINDOW_FULLSCREEN) != 0) {
            std.log.err("SDL_SetWindowFullscreen failed: {s}", .{SDL.getError()});
            return error.SdlSetWindowFullscreenFailed;
        }

        if (SDL.renderSetLogicalSize(context, width, height) != 0) {
            std.log.err("SDL_RenderSetLogicalSize failed: {s}", .{SDL.getError()});
            return error.SdlRenderSetLogicalSizeFailed;
        }
    }

    pub fn deinit(self: *Game) void {
        SDL.destroyRenderer(self.context);
        SDL.destroyWindow(self.window);
        SDL.quit();
    }

    pub fn run(self: *Game) void {
        while (self.isRunning) {
            self.processEvent();
            self.update();
        }
    }

    fn update(self: *Game) void {
        const wait = MILLION_SECS_PER_FRAME - @as(f32, @floatFromInt(SDL.getTicks())) + self.millionSecsPreviousFrame;
        if (wait > 0.0 and wait <= MILLION_SECS_PER_FRAME) {
            SDL.delay(@intFromFloat(wait));
        }
        const deltaTime: f64 = (@as(f32, @floatFromInt(SDL.getTicks())) - self.millionSecsPreviousFrame) / 1000.0;
        self.millionSecsPreviousFrame = @floatFromInt(SDL.getTicks());
        std.debug.print("delta time: {}\n", .{deltaTime});
    }

    fn processEvent(self: *Game) void {
        var event: SDL.Event = undefined;
        while (SDL.pollEvent(&event)) {
            switch (event.type) {
                SDL.EventType.QUIT => {
                    self.isRunning = false;
                    break;
                },
                SDL.EventType.KEYDOWN => {
                    if (event.key.keysym.sym == SDL.KeyCode.ESCAPE) {
                        self.isRunning = false;
                    }
                    break;
                },
                else => {
                    break;
                },
            }
        }
    }
};
