class VerificationQuestionsController < ApplicationController
    before_action :require_login
    before_action :set_found_item
  
    def new
      # Initialize up to 10 empty question forms
      @questions = Array.new(3) { @found_item.verification_questions.build } # default 3
    end
  
    def create
      if params[:commit] == "Skip"
        flash[:notice] = "✅ Item posted successfully without verification questions."
        redirect_to feed_found_items_path
        return
      end
  
      questions_params = params.require(:verification_questions)
  
      questions_params.each_value do |q_params|
        next if q_params[:question].blank?
  
        @found_item.verification_questions.create!(
          question: q_params[:question],
          option_a: q_params[:option_a],
          option_b: q_params[:option_b],
          option_c: q_params[:option_c],
          option_d: q_params[:option_d],
          correct_option: q_params[:correct_option]
        )
      end
  
      flash[:notice] = "✅ Item posted with verification questions!"
      redirect_to feed_found_items_path
    end
  
    private
  
    def set_found_item
      @found_item = FoundItem.find(params[:found_item_id])
    end
  end  