class LostItem < ApplicationRecord
  belongs_to :user
  has_many :matches, dependent: :destroy
  has_many :found_items, through: :matches
  
  # Photos stored on Cloudinary for Heroku deployment
  has_many_attached :photos
  
  validates :item_type, presence: true, inclusion: { in: %w[phone laptop textbook id keys wallet backpack other] }
  validates :description, presence: true, length: { minimum: 10, maximum: 500 }
  validates :location, presence: true
  validates :lost_date, presence: true
  validates :status, presence: true, inclusion: { in: %w[active found closed] }
  
  before_validation :set_defaults
  
  scope :active, -> { where(status: 'active') }
  scope :by_type, ->(type) { where(item_type: type) }
  scope :by_location, ->(location) do
    loc = location.to_s.strip.downcase
    return all if loc.blank?

    synonyms = {
      /lerner alfredo hall/ => 'lerner',
      /lerner hall/ => 'lerner',
      /low library/ => 'low',
      /butler library/ => 'butler'
    }

    synonyms.each do |pat, replacement|
      loc = loc.gsub(pat, replacement)
    end

    tokens = loc.scan(/\w+/)
    return all if tokens.empty?

    where_clause = tokens.map { |_| "LOWER(location) LIKE ?" }.join(' AND ')
    where([where_clause, *tokens.map { |t| "%#{t}%" }])
  end
  scope :recent, -> { where('lost_date >= ?', 30.days.ago) }
  
  def verification_questions_array
    JSON.parse(verification_questions || '[]')
  end
  
  def verification_questions_array=(questions)
    self.verification_questions = questions.to_json
  end
  
  def find_potential_matches
    FindMatchesJob.perform_later(self.id, self.class.name)
  end
  
  def mark_as_found!
    transaction do
      update!(status: 'found')
      matches.where(status: 'pending').update_all(status: 'cancelled')
    end
  rescue ActiveRecord::RecordInvalid, ActiveModel::UnknownAttributeError
    update_column(:status, 'found') rescue nil
  end
  
  def close!
    update!(status: 'closed')
  end
  
  private
  
  def set_defaults
    self.status ||= 'active'
  end
end
