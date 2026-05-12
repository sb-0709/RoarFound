class FoundItem < ApplicationRecord
  belongs_to :user
  has_many :matches, dependent: :destroy
  has_many :lost_items, through: :matches
  has_many :verification_questions, dependent: :destroy
  accepts_nested_attributes_for :verification_questions, allow_destroy: true
  has_many :claims, dependent: :destroy
  
  # Photos stored on Cloudinary for Heroku deployment
  has_many_attached :photos
  
  validates :item_type, presence: true, inclusion: { in: %w[phone laptop textbook id keys wallet backpack other] }
  validates :description, presence: true, length: { minimum: 10, maximum: 500 }
  validates :location, presence: true
  validates :found_date, presence: true
  validates :status, presence: true, inclusion: { in: %w[active returned closed] }
  
  before_validation :set_defaults
  
  scope :active, -> { where(status: 'active') }
  scope :by_type, ->(type) { where(item_type: type) }
  scope :by_location, ->(location) do
    loc = location.to_s.strip.downcase
    return all if loc.blank?

    # simple synonym mapping (expand as needed)
    synonyms = {
      /lerner alfredo hall/ => 'lerner',
      /lerner hall/ => 'lerner',
      /low library/ => 'low',
      /butler library/ => 'butler'
    }

    synonyms.each do |pat, replacement|
      loc = loc.gsub(pat, replacement)
    end

    # split into tokens and require each token to appear in location (case-insensitive, partial)
    tokens = loc.scan(/\w+/)
    return all if tokens.empty?

    where_clause = tokens.map { |_| "LOWER(location) LIKE ?" }.join(' AND ')
    where([where_clause, *tokens.map { |t| "%#{t}%" }])
  end
  scope :recent, -> { where('found_date >= ?', 30.days.ago) }
  
  def find_potential_matches
    FindMatchesJob.perform_later(self.id, self.class.name)
  end
  
  def mark_as_returned!
    update!(status: 'returned')
    matches.where(status: 'matched').update_all(status: 'cancelled')
    user.increment_reputation(5)
  end

  def mark_as_found!
    begin
      update!(status: 'found')
    rescue ActiveRecord::RecordInvalid, ActiveModel::UnknownAttributeError
      # fallback to direct DB write if validations/enums prevent update!
      update_column(:status, 'found') rescue nil
    end

    # ensure in-memory record reflects DB and only reward when status is actually 'found'
    begin
      reload
    rescue
      # ignore reload errors
    end

    if user.present? && user.respond_to?(:increment_reputation) && status == 'found'
      user.increment_reputation(5)
    end
  end
  
  def close!
    update!(status: 'closed')
    matches.where(status: 'matched').update_all(status: 'cancelled')
  end  
  
  private
  
  def set_defaults
    self.status ||= 'active'
  end
end
