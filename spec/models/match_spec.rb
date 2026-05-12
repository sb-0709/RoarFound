require 'rails_helper'

RSpec.describe Match, type: :model do
  describe 'associations' do
    it { should belong_to(:found_item) }
    it { should belong_to(:lost_item).optional }
    it { should belong_to(:claimer).optional }
  end

  describe 'validations' do
    subject { build(:match) }

    it { should validate_presence_of(:similarity_score) }
    it { should validate_inclusion_of(:status).in_array(%w[pending matched claimed approved rejected]) }
    
    it 'validates similarity_score is between 0 and 1' do
      match = build(:match, similarity_score: 1.5)
      expect(match).not_to be_valid
      
      match = build(:match, similarity_score: -0.5)
      expect(match).not_to be_valid
      
      match = build(:match, similarity_score: 0.75)
      expect(match).to be_valid
    end
    
    it 'sets default status to pending' do
      match = build(:match, status: nil)
      match.valid? # trigger callbacks
      expect(match.status).to eq('pending')
    end
  end

  describe 'scopes' do
    let!(:pending_match) { create(:match, status: 'pending') }
    let!(:matched_match) { create(:match, status: 'matched') }
    let!(:claimed_match) { create(:match, status: 'claimed') }
    let!(:approved_match) { create(:match, status: 'approved') }
    let!(:rejected_match) { create(:match, status: 'rejected') }
    let!(:recent_match) { create(:match, created_at: 10.days.ago) }
    let!(:old_match) { create(:match, created_at: 40.days.ago) }

    describe '.pending' do
      it 'returns only pending matches' do
        expect(Match.pending).to include(pending_match)
        expect(Match.pending).not_to include(matched_match)
      end
    end

    describe '.matched' do
      it 'returns only matched status' do
        expect(Match.matched).to include(matched_match)
      end
    end

    describe '.claimed' do
      it 'returns only claimed status' do
        expect(Match.claimed).to include(claimed_match)
      end
    end

    describe '.approved' do
      it 'returns only approved status' do
        expect(Match.approved).to include(approved_match)
      end
    end

    describe '.rejected' do
      it 'returns only rejected status' do
        expect(Match.rejected).to include(rejected_match)
      end
    end

    describe '.recent' do
      it 'returns matches from last 30 days' do
        expect(Match.recent).to include(recent_match)
        expect(Match.recent).not_to include(old_match)
      end
    end
  end

  describe 'default values' do
    it 'sets status to pending by default' do
      match = Match.new
      match.valid?
      expect(match.status).to eq('pending')
    end

    it 'sets verification_answers to {} by default' do
      match = Match.new
      match.valid?
      expect(match.verification_answers).to eq('{}')
    end
  end

  describe '#verification_answers_array' do
    it 'returns parsed JSON' do
      match = create(:match, verification_answers: '{"key": "value"}')
      expect(match.verification_answers_array).to eq({"key" => "value"})
    end

    it 'returns empty hash when verification_answers is nil' do
      match = create(:match, verification_answers: nil)
      expect(match.verification_answers_array).to eq({})
    end
  end

  describe '#verification_answers_array=' do
    it 'converts hash to JSON string' do
      match = Match.new
      match.verification_answers_array = {key: "value"}
      expect(match.verification_answers).to eq('{"key":"value"}')
    end
  end

  describe '#claim!' do
    it 'updates status to claimed' do
      match = create(:match, status: 'pending')
      match.claim!
      expect(match.status).to eq('claimed')
    end
  end

  describe '#approve!' do
    let(:lost_item) { create(:lost_item, status: 'active') }
    let(:found_item) { create(:found_item, status: 'active') }
    let(:match) { create(:match, lost_item: lost_item, found_item: found_item, status: 'pending') }

    it 'updates status to approved' do
      match.approve!
      expect(match.status).to eq('approved')
    end

    it 'marks lost item as found' do
      match.approve!
      lost_item.reload
      expect(lost_item.status).to eq('found')
    end

    it 'marks found item as returned' do
      match.approve!
      found_item.reload
      expect(found_item.status).to eq('returned')
    end

    it 'works when lost_item is nil' do
      match = create(:match, lost_item: nil, found_item: found_item)
      expect { match.approve! }.not_to raise_error
    end
  end

  describe '#reject!' do
    it 'updates status to rejected' do
      match = create(:match, status: 'pending')
      match.reject!
      expect(match.status).to eq('rejected')
    end
  end

  describe '#notify_claimer_on_status_change' do
    let(:user) { create(:user) }
    let(:found_item) { create(:found_item) }
    let(:match) { create(:match, claimer: user, found_item: found_item, status: 'pending') }

    it 'creates notification when status changes to approved' do
      expect {
        match.update!(status: 'approved')
      }.to change { Notification.count }.by(1)
      
      notification = Notification.last
      expect(notification.user).to eq(user)
      expect(notification.action).to eq('approved')
    end

    it 'creates notification when status changes to rejected' do
      expect {
        match.update!(status: 'rejected')
      }.to change { Notification.count }.by(1)
      
      notification = Notification.last
      expect(notification.user).to eq(user)
      expect(notification.action).to eq('rejected')
    end

    it 'does not create notification for other status changes' do
      match.update!(status: 'claimed')
      expect {
        match.update!(status: 'matched')
      }.not_to change { Notification.count }
    end

    it 'does not create notification when no claimer' do
      match.update!(claimer: nil)
      expect {
        match.update!(status: 'approved')
      }.not_to change { Notification.count }
    end
  end
end
