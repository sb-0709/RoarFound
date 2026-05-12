require 'rails_helper'

RSpec.describe ApplicationMailer, type: :mailer do
  describe 'default configuration' do
    it 'has correct default from address' do
      expect(ApplicationMailer.default[:from]).to eq('RoarFound <noreply@roarfound.com>')
    end

    it 'has correct mailer layout' do
      expect(ApplicationMailer._layout).to eq('mailer')
    end
  end

  describe 'inheritance' do
    it 'inherits from ActionMailer::Base' do
      expect(ApplicationMailer).to be < ActionMailer::Base
    end
  end
end
