#=
There exists the `uinput` kernel in Linux that makes it possible to emulate input devides from userspace

PyAutoGUI uses XLib to do the work, but shall be using libevdev for the job as that is a more direct interface
and probably will be a better way to do stuff. And also should work with every linux system.
=#

module LinuxHelper

include("libevdev.jl")
using .Libevdev

# export
export create_mouse, move_mouse, destroy_uinput

"""
Creating a mouse input which can be understood by normal desktops that use stuff like
libinput. If say I just create a thing to move the cursor, it doesn't really work - as 
a normal mouse has three extra buttons that need to be included for.

Using a tablet interface as we are using system calls, thus saying a cursor to 
move by say 5 units might not translate to exactly 5 units - can be less or more based on
the stuff that dictates movement like cursor acceleration. Thus using a tablet interface that 
works with ABS - removes the hassel.

Though I guess if you are trying to make a thing to fool a detection software,
it would be smarter to have rel inputs and correct them with a feedback loop (kinda) on the fly
to make it look human - shall deal with it later (maybe)
"""

mutable struct VMouse  # Virtual-Mouse
	uidev::LibUinputPtr  # the device
	x::Int  # the current pos (tracking it as easier to access, than calling the value each time)
	y::Int
	max_x::Int  # for calc (making sure stuff within bounds)
	max_y::Int
end


"""
create_mouse()

Creates a new virtual input device (only one can operate at a time, but can be useful when dealing
with different portions of stuff? - its not a bug but a feature). Uses absolute positioning for
pixel-perfect cursor control.

Later should have a thing that enforces bounds - right now doesn't do it. Currently a bug,
but if enforced can be seen as a feature, as we can have different inputs (not ideal) for 
different portions of the screen and implement different logics for each. 
"""
function create_mouse()
	# create a new input and give it a name
	dev = libevdev_new()
	libevdev_set_name(dev, "temp_mouse")

	# enable standard stuff in a mouse
	libevdev_enable_event_type(dev, EV_REL)
	libevdev_enable_event_code(dev, EV_REL, REL_X)  # data field is auto null
	libevdev_enable_event_code(dev, EV_REL, REL_Y)

	libevdev_enable_event_type(dev, EV_KEY)
	libevdev_enable_event_code(dev, EV_KEY, BTN_RIGHT)
	libevdev_enable_event_code(dev, EV_KEY, BTN_LEFT)
	libevdev_enable_event_code(dev, EV_KEY, BTN_MIDDLE)

	# sync it
	libevdev_enable_event_type(dev, EV_SYN)
	libevdev_enable_event_code(dev, EV_SYN, SYN_REPORT)

	# create a uinput with it, free the original input and return the uinput
	uidev = libevdev_uinput_create_from_device(dev)
	libevdev_free(dev)

	return uidev
end

function move_mouse(uidev::LibUinputPtr, x_val_rel::Int, y_val_rel::Int)
	# performs the movement - send x, y data and sync it
	libevdev_uinput_write_event(uidev, EV_REL, REL_X, x_val_rel)
	libevdev_uinput_write_event(uidev, EV_REL, REL_Y, y_val_rel)
	libevdev_uinput_write_event(uidev, EV_SYN, SYN_REPORT, 0)
end

function destroy_uinput(uidev)
	# destroys an input
	libevdev_uinput_destroy(uidev)
end




end # end LinuxHelper module