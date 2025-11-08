#=
There exists the `uinput` kernel in Linux that makes it possible to emulate input devides from userspace

PyAutoGUI uses XLib to do the work, but shall be using libevdev for the job as that is a more direct interface
and probably will be a better way to do stuff. And also should work with every linux system.
=#

module LinuxHelper

include("libevdev.jl")
using .Libevdev


"""
Creating a mouse input which can be understood by normal desktops that use stuff like
libinput. If say I just create a thing to move the cursor, it doesn't really work - as 
a normal mouse has three extra buttons that need to be included for.

"""
function create_mouse()
	dev = libevdev_new()
	libevdev_set_name(dev, "temp_mouse")

	libevdev_enable_event_type(dev, EV_REL)
	libevdev_enable_event_code(dev, EV_REL, REL_X)  # data field is auto null
	libevdev_enable_event_code(dev, EV_REL, REL_Y)

	libevdev_enable_event_type(dev, EV_KEY)
	libevdev_enable_event_code(dev, EV_KEY, BTN_RIGHT)
	libevdev_enable_event_code(dev, EV_KEY, BTN_LEFT)
	libevdev_enable_event_code(dev, EV_KEY, BTN_MIDDLE)

	libevdev_enable_event_type(dev, EV_SYN)
	libevdev_enable_event_code(dev, EV_SYN, SYN_REPORT)

	uidev = libevdev_uinput_create_from_device(dev)
	libevdev_free(dev)

	return uidev
end

function move_mouse(uidev::LibUinputPtr, x_val_rel::Int, y_val_rel::Int)
	libevdev_uinput_write_event(uidev, EV_REL, REL_X, x_val_rel)
	libevdev_uinput_write_event(uidev, EV_REL, REL_Y, y_val_rel)

	libevdev_uinput_write_event(uidev, EV_SYN, SYN_REPORT, 0)
end

function destroy_uinput(uidev)
	libevdev_uinput_destroy(uidev)
end




end # end LinuxHelper module