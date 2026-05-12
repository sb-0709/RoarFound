require 'rails_helper'

RSpec.describe Notification, type: :model do
  describe 'associations' do
    it { should belong_to(:user) }
    it { should belong_to(:notifiable) }
  end

  describe 'validations' do
    subject { build(:notification) }

    # Note: The Notification model doesn't have validations defined yet
    # Database-level foreign key constraints exist for user_id and polymorphic associations
    # These tests verify the model structure, not validations
  end

  describe 'scopes' do
    let!(:read_notification) { create(:notification, read: true) }
    let!(:unread_notification) { create(:notification, read: false) }

    describe '.unread' do
      it 'returns only unread notifications' do
        expect(Notification.unread).to include(unread_notification)
        expect(Notification.unread).not_to include(read_notification)
      end
    end
  end

  describe '#mark_read!' do
    it 'marks the notification as read' do
      notification = create(:notification, read: false)
      
      expect {
        notification.mark_read!
      }.to change { notification.read }.from(false).to(true)
    end

    it 'persists the change to the database' do
      notification = create(:notification, read: false)
      notification.mark_read!
      
      expect(Notification.find(notification.id).read).to be true
    end

    it 'updates the record' do
      notification = create(:notification, read: false)
      
      expect {
        notification.mark_read!
      }.to change { notification.updated_at }
    end
  end

  describe 'polymorphic associations' do
    it 'can belong to a match' do
      match = create(:match)
      notification = create(:notification, notifiable: match)
      
      expect(notification.notifiable).to eq(match)
    end

    it 'can belong to a lost_item' do
      lost_item = create(:lost_item)
      notification = create(:notification, notifiable: lost_item)
      
      expect(notification.notifiable).to eq(lost_item)
    end

    it 'can belong to a found_item' do
      found_item = create(:found_item)
      notification = create(:notification, notifiable: found_item)
      
      expect(notification.notifiable).to eq(found_item)
    end
  end

  describe 'default values' do
    it 'defaults read to false' do
      notification = Notification.new
      expect(notification.read).to be false
    end
  end

  describe 'message handling' do
    it 'can be created with a message' do
      notification = create(:notification, message: "Test message")
      expect(notification.message).to eq("Test message")
    end

    it 'can be created without a message' do
      notification = create(:notification, message: nil)
      expect(notification.message).to be_nil
    end
  end
end
