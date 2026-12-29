class PagesController < ApplicationController
  allow_unauthenticated_access

  def explore
    @programs = Program.all
  end

  def about_us
    @values = I18n.t("about.values")
    @instructors = Program.find(:kids).instructors
  end

  def programs
    @programs = Program.all
  end

  def program
    @program = Program.find(params[:id])
    @other_programs = Program.others(@program.key)
  end
end
