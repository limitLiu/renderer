const std = @import("std");
const zig_metal = @import("zig_metal");
const metal = zig_metal.gen;
const appkit = zig_metal.extras.appkit;
const metalkit = zig_metal.extras.metalkit;

const NSApplication = appkit.NSApplication;
const NSWindow = appkit.NSWindow;
const MTKView = metalkit.MTKView;

const NSObjectInterfaceWindow = metal.NSObjectInterfaceMixin(NSWindow, "NSWindow");
const NSObjectInterfaceView = metal.NSObjectInterfaceMixin(MTKView, "MTKView");
const NSNotificationInterface = metal.NSNotificationInterfaceMixin(metal.NSNotification, "NSNotification");
const NSObjectProtocolDevice = metal.NSObjectProtocolMixin(metal.MTLDevice, "MTLDevice");
const NSObjectProtocolCommandQueue = metal.NSObjectProtocolMixin(metal.MTLCommandQueue, "MTLCommandQueue");
const NSObjectProtocolWindow = metal.NSObjectProtocolMixin(NSWindow, "NSWindow");
const NSObjectProtocolView = metal.NSObjectProtocolMixin(MTKView, "MTKView");
const NSStringInterface = metal.NSStringInterfaceMixin(metal.NSString, "NSString");
const MTKViewInterface = metalkit.MTKViewInterfaceMixin(MTKView, "MTKView");
const MTLDeviceProtocol = metal.MTLDeviceProtocolMixin(metal.MTLDevice, "MTLDevice");
const MTLCommandQueueProtocol = metal.MTLCommandQueueProtocolMixin(metal.MTLCommandQueue, "MTLCommandQueue");
const MTLCommandBufferProtocol = metal.MTLCommandBufferProtocolMixin(metal.MTLCommandBuffer, "MTLCommandBuffer");
const MTLCommandEncoderProtocol = metal.MTLCommandEncoderProtocolMixin(metal.MTLRenderCommandEncoder, "MTLRenderCommandEncoder");

const Renderer = struct {
    device: *metal.MTLDevice = undefined,
    command_queue: *metal.MTLCommandQueue = undefined,

    const Self = @This();

    pub fn init(self: *Self, device: *metal.MTLDevice) void {
        self.device = device;
        self.command_queue = MTLDeviceProtocol.newCommandQueue(device) orelse {
            @panic("Failed to create command queue");
        };
    }

    pub fn deinit(self: *Self) void {
        NSObjectProtocolCommandQueue.release(self.command_queue);
        NSObjectProtocolDevice.release(self.device);
    }

    pub fn draw(self: *Self, view: *MTKView) void {
        const command_buffer = MTLCommandQueueProtocol.commandBuffer(self.command_queue) orelse {
            @panic("Failed to create command buffer");
        };

        const render_pass_descriptor = MTKViewInterface.currentRenderPassDescriptor(view) orelse {
            @panic("Failed to get current render pass descriptor");
        };

        const command_encoder = MTLCommandBufferProtocol.renderCommandEncoderWithDescriptor(
            command_buffer,
            render_pass_descriptor,
        ) orelse {
            @panic("Failed to create command encoder");
        };

        const drawable = MTKViewInterface.currentDrawable(view) orelse {
            @panic("Failed to get current drawable");
        };

        MTLCommandEncoderProtocol.endEncoding(command_encoder);
        MTLCommandBufferProtocol.presentDrawable(command_buffer, drawable);
        MTLCommandBufferProtocol.commit(command_buffer);
    }
};

const MetalViewDelegate = struct {
    renderer: Renderer = undefined,

    const Self = @This();

    pub fn init(device: *metal.MTLDevice) Self {
        var result: Self = undefined;
        result.renderer.init(device);
        return result;
    }

    pub fn deinit(self: *Self) void {
        self.renderer.deinit();
    }

    pub fn drawInMTKView(self: *Self, view: *MTKView) void {
        self.renderer.draw(view);
    }
};

const AppDelegate = struct {
    window: ?*NSWindow = null,
    device: ?*metal.MTLDevice = null,
    view: ?*MTKView = null,
    view_delegate: ?MetalViewDelegate = null,

    const Self = @This();

    pub fn applicationWillFinishLaunching(_: *Self, notification: *metal.NSNotification) void {
        const app: *NSApplication = @ptrCast(NSNotificationInterface.object(notification));
        app.setActivationPolicy(.ActivationPolicyRegular);
    }

    pub fn applicationDidFinishLaunching(self: *Self, notification: *metal.NSNotification) void {
        const frame = metal.CGRect{
            .origin = .{ .x = 100, .y = 100 },
            .size = .{ .width = 960, .height = 544 },
        };

        const window = NSObjectInterfaceWindow.alloc().initWithContentRectStyleMaskBackingDefer(
            frame,
            appkit.NSWindowStyleMaskClosable |
                appkit.NSWindowStyleMaskTitled |
                appkit.NSWindowStyleMaskResizable,
            .BackingStoreBuffered,
            false,
        );
        self.window = window;

        const device = metal.MTLCreateSystemDefaultDevice() orelse {
            @panic("Failed to create Metal device");
        };
        self.device = device;

        const view = MTKViewInterface.initWithFrameDevice(NSObjectInterfaceView.alloc(), frame, device);
        self.view = view;
        MTKViewInterface.setColorPixelFormat(view, metal.MTLPixelFormat.MTLPixelFormatBGRA8Unorm_sRGB);
        MTKViewInterface.setClearColor(view, metal.MTLClearColorMake(1.0, 0.0, 0.0, 1.0));
        self.view_delegate = MetalViewDelegate.init(device);
        MTKViewInterface.setDelegate(view, &self.view_delegate.?);

        window.setContentView(@ptrCast(view));
        window.setTitle(NSStringInterface.stringWithUTF8String("Apple Metal"));
        window.makeKeyAndOrderFront(null);

        const app: *NSApplication = @ptrCast(NSNotificationInterface.object(notification));
        app.activateIgnoringOtherApps(true);
    }

    pub fn applicationShouldTerminateAfterLastWindowClosed(_: *Self, _: *metal.NSNotification) bool {
        return true;
    }

    pub fn deinit(self: *Self) void {
        if (self.view_delegate) |*view_delegate| {
            view_delegate.deinit();
        }

        if (self.view) |view| {
            NSObjectProtocolView.release(view);
        }

        if (self.window) |window| {
            NSObjectProtocolWindow.release(window);
        }
    }
};

pub fn main() !void {
    const app = NSApplication.sharedApplication() orelse {
        @panic("No NSApplication instance");
    };

    var delegate = AppDelegate{};
    defer delegate.deinit();

    app.setDelegate(&delegate);
    app.run();
}
