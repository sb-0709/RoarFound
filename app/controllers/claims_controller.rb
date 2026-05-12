class ClaimsController < ApplicationController
  before_action :require_login

  def new
    @found_item = FoundItem.find(params[:found_item_id])
    @claim = Claim.new(found_item: @found_item)

    if @found_item.verification_questions.any?
      @found_item.verification_questions.each do |q|
        @claim.claim_answers.build(verification_question: q)
      end
    end
  end

  def create
    @claim = Claim.new(claim_params)
    @claim.user = current_user
    @found_item = @claim.found_item || FoundItem.find(params[:found_item_id])
  
    # Ensure claim_answers have correct associations
    if @claim.claim_answers.empty? && @found_item.verification_questions.any?
      @found_item.verification_questions.each do |vq|
        @claim.claim_answers.build(verification_question: vq)
      end
    end
  
    if @claim.save
      # Always check for existing match first
      existing_match = Match.find_by(claimer: current_user, found_item: @found_item)
  
      if existing_match
        redirect_to found_item_claim_path(@found_item, @claim),
          notice: "✅ You’ve already successfully claimed this item earlier."
        return
      end
  
      # Handle verification result
      if @claim.passed_verification? || @found_item.verification_questions.empty?
        # Compute actual match score (correct / total)
        total_questions = @claim.claim_answers.count.nonzero? || 1
        score = @claim.correct_answer_count.to_f / total_questions
  
        # Create new match using dynamic score
        match = Match.create!(
          lost_item: nil,
          found_item: @found_item,
          claimer: current_user,
          similarity_score: score,
          status: "pending"
        )
        
        # Create in-app notification for the founder
        msg = "#{current_user.display_name} has claimed your found #{@found_item.item_type}."
        Notification.create!(
          user: @found_item.user,
          action: 'claim_received',
          notifiable: match,
          message: msg
        )
        
        # Pass a flag so show page knows it's freshly submitted
        redirect_to found_item_claim_path(@found_item, @claim, just_submitted: true),
          notice: "✅ Claim submitted! It has been sent to the founder for approval."
  
      else
        # Failed verification
        redirect_to [@found_item, @claim],
          alert: "❌ Verification failed. You must answer at least 50% of the questions correctly."
      end
    else
      # Claim validation failed
      flash.now[:alert] = "❌ Unable to save claim. Please ensure all fields are filled correctly."
      render :new, status: :unprocessable_entity
    end
  end      

  def show
    @claim = Claim.find(params[:id])
    @found_item = @claim.found_item
    @existing_match = Match.find_by(claimer: current_user, found_item: @found_item)
    @status = @claim.passed_verification? ? "passed" : "failed"
    @just_submitted = params[:just_submitted].present?
  
    # Only clear flash when this is *not* a fresh submission
    flash.discard if @existing_match.present? && !@just_submitted
  end  

  private

  def rebuild_missing_questions
    return unless @found_item && @claim
    existing_ids = @claim.claim_answers.map(&:verification_question_id).compact
    @found_item.verification_questions.each do |vq|
      unless existing_ids.include?(vq.id)
        @claim.claim_answers.build(verification_question: vq)
      end
    end
  end
  
  def claim_params
    params.require(:claim).permit(
      :description,
      :found_item_id,
      claim_answers_attributes: [:id, :verification_question_id, :selected_option]
    )
  end
end