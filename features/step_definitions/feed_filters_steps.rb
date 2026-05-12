# Step definitions for feed filtering and sorting
Given('the following found items exist:') do |table|
  table.hashes.each do |row|
    desc = row['description'] || "Item #{SecureRandom.hex(4)}"
    desc = desc.to_s
    desc = desc.ljust(12, '.') if desc.length < 10
    create(:found_item,
      user: User.first || @user || User.last,
      item_type: row['item_type'] || 'other',
      description: desc,
      location: row['location'] || 'Unknown',
      found_date: Date.parse(row['found_date'] || Date.today.to_s)
    )
  end
end

Given('the following lost items exist:') do |table|
  table.hashes.each do |row|
    desc = row['description'] || "Item #{SecureRandom.hex(4)}"
    desc = desc.to_s
    desc = desc.ljust(12, '.') if desc.length < 10
    create(:lost_item,
      user: User.first || @user || User.last,
      item_type: row['item_type'] || 'other',
      description: desc,
      location: row['location'] || 'Unknown',
      lost_date: Date.parse(row['lost_date'] || Date.today.to_s)
    )
  end
end

When('I filter the found feed with:') do |table|
  # Build query params from a simple key/value table (use rows_hash for vertical tables)
  params = {}
  kv = table.rows_hash
  kv.each do |field, value|
    case field.to_s.strip
    when 'item_type'
      params['item_type'] = value
    when 'location'
      params['location'] = value
    when 'start_date'
      params['start_date'] = value
    when 'end_date'
      params['end_date'] = value
    when 'sort'
      params['sort'] = value
    end
  end
  query = params.to_query
  visit feed_found_items_path + (query.empty? ? '' : "?#{query}")
end

When('I filter the lost feed with:') do |table|
  params = {}
  kv = table.rows_hash
  kv.each do |field, value|
    case field.to_s.strip
    when 'item_type'
      params['item_type'] = value
    when 'location'
      params['location'] = value
    when 'start_date'
      params['start_date'] = value
    when 'end_date'
      params['end_date'] = value
    when 'sort'
      params['sort'] = value
    end
  end
  query = params.to_query
  visit feed_lost_items_path + (query.empty? ? '' : "?#{query}")
end

Then('"{string}" should appear before "{string}" in the found feed') do |first_text, second_text|
  # collect the primary description text from each card in order
  cards = all('div.feed-grid div.card')
  texts = cards.map do |c|
    # first paragraph in .card-content is the description
    c.find('.card-content').all('p')[0].text rescue ''
  end
  first_idx = texts.index { |t| t.include?(first_text) }
  second_idx = texts.index { |t| t.include?(second_text) }
  expect(first_idx).not_to be_nil
  expect(second_idx).not_to be_nil
  expect(first_idx).to be < second_idx
end

  Then('I should see {string} on the page') do |text|
    expect(page).to have_content(text)
  end

  Then('{string} should appear before {string} in the found feed') do |first_text, second_text|
    # delegate to the existing implementation by collecting card descriptions
    cards = all('div.feed-grid div.card')
    texts = cards.map do |c|
      c.find('.card-content').all('p')[0].text rescue ''
    end
    first_idx = texts.index { |t| t.include?(first_text) }
    second_idx = texts.index { |t| t.include?(second_text) }
    expect(first_idx).not_to be_nil
    expect(second_idx).not_to be_nil
    expect(first_idx).to be < second_idx
  end

  Then('{string} should appear before {string} in the lost feed') do |first_text, second_text|
    # same as the found-feed ordering assertion but scoped to the lost feed view
    cards = all('div.feed-grid div.card')
    texts = cards.map do |c|
      c.find('.card-content').all('p')[0].text rescue ''
    end
    first_idx = texts.index { |t| t.include?(first_text) }
    second_idx = texts.index { |t| t.include?(second_text) }
    expect(first_idx).not_to be_nil
    expect(second_idx).not_to be_nil
    expect(first_idx).to be < second_idx
  end
