class DeployChecksController < ApplicationController
  def show
    no_store
    @check = DeployCheck.last
  end
end
