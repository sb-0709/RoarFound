class CreateClaimAnswers < ActiveRecord::Migration[8.0]
  def change
    create_table :claim_answers do |t|
      t.references :claim, null: false, foreign_key: true
      t.references :verification_question, null: false, foreign_key: true
      t.string :selected_option
      t.boolean :correct

      t.timestamps
    end
  end
end
