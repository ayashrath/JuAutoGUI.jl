#=
There exists the `uinput` kernel in Linux that makes it possible to emulate input devides from userspace

PyAutoGUI uses XLib to do the work, but shall be using libevdev for the job as that is a more direct interface
and probably will be a better way to do stuff. And also should work with every linux system.
=#

