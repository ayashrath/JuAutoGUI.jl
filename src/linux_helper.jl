#=
There exists the `uinput` kernel in Linux that makes it possible to emulate input devides from userspace

PyAutoGUI uses XLib to do the work, but shall be using libevdev for the job as that is a more direct interface
and probably will be a better way to do stuff. And also should work with every linux system.
=#

module LinuxHelper


function create_mouse()
	# create new
	# set name - optional?
	# set the usual stuff
	# sync them
	# create a uinput from it
	# return it
end



end # end LinuxHelper module