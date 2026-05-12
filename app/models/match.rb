class Match < ApplicationRecord
  belongs_to :lost_item, optional: true
  belongs_to :found_item
  belongs_to :claimer, class_name: "User", optional: true

  def claim
    Claim.where(user_id: claimer_id, found_item_id: found_item_id).order(created_at: :desc).first
  end  

  validates :similarity_score, presence: true, numericality: { in: 0.0..1.0 }
  validates :status, presence: true, inclusion: { in: %w[pending matched claimed approved rejected] }

  before_validation :set_defaults

  # -------------------------------
  # Scopes
  # -------------------------------
  scope :pending,  -> { where(status: 'pending') }
  scope :matched,  -> { where(status: 'matched') }
  scope :claimed,  -> { where(status: 'claimed') }
  scope :approved, -> { where(status: 'approved') }
  scope :rejected, -> { where(status: 'rejected') }
  scope :recent,   -> { where('created_at >= ?', 30.days.ago) }

  # -------------------------------
  # JSON Helpers
  # -------------------------------
  def verification_answers_array
    JSON.parse(verification_answers || '{}')
  end

  def verification_answers_array=(answers)
    self.verification_answers = answers.to_json
  end

  # -------------------------------
  # Lifecycle Methods
  # -------------------------------
  def claim!
    update!(status: 'claimed')
  end

  def approve!
    update!(status: 'approved')
    lost_item.mark_as_found! if lost_item.present?
    found_item.mark_as_returned! if found_item.present?
  end

  def reject!
    update!(status: 'rejected')
  end
  after_update :notify_claimer_on_status_change

  # -------------------------------
  # Internal
  # -------------------------------
  private

  def set_defaults
    self.status ||= 'pending'
    self.verification_answers ||= '{}'
  end

  def notify_claimer_on_status_change
    return unless saved_change_to_status?
    return unless claimer.present?
    # only notify claimer for approve/reject
    case status
    when 'approved'
      msg = "Your claim for '#{found_item&.description || 'item'}' was approved by the poster."
      Notification.create!(user: claimer, action: 'approved', notifiable: self, message: msg)
    when 'rejected'
      msg = "Your claim for '#{found_item&.description || 'item'}' was rejected by the poster."
      Notification.create!(user: claimer, action: 'rejected', notifiable: self, message: msg)
    end
  end
end
