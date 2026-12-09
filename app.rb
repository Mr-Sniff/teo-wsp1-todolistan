require 'debug'
require "awesome_print"

class App < Sinatra::Base
  register Sinatra::Reloader

  def db
    return @db if @db

    @db = SQLite3::Database.new(DB_PATH)
    @db.results_as_hash = true

    return @db
  end

  get '/todos' do
    @todos = db.execute("SELECT * from todos")
    @categories = db.execute("SELECT * from categories")
    ap @todos
    erb(:'todos/index')
  end

  get '/todos/category_view/:id' do |id|
    @category = db.execute("SELECT * FROM categories WHERE id =?", id).first
    @todos = db.execute("SELECT * FROM todos WHERE category_id =?", id)
    erb(:'todos/category_view')
  end



  get '/todos/new' do
    erb :"todos/new"
  end

  post '/todo' do
    ap params
    name = params["todo_name"]
    desc = params["todo_description"]
    db.execute("INSERT INTO todos (name, description, completed) VALUES (?, ?, ?)", [name, desc, 0])
    redirect('/todos')
  end

  get '/todos/:id' do | id |
    @todo = db.execute('SELECT * FROM todos WHERE id=?',id).first
    ap @todo
    erb(:"todos/show")
  end

  get '/todos/:id/edit' do | id |
    @todo = db.execute('SELECT * FROM todos WHERE id=?',id).first
    ap @todo
    erb :"todos/edit"
  end


  post "/todos/:id/update" do | id |
    name = params["todo_name"]
    desc = params["todo_description"]
    ap params
    db.execute("UPDATE todos
      SET name =?, description=? WHERE id =?", [name, desc, id])

    redirect("/todos")
  end

  post '/todos/:id/check' do |id|
    value = params["todo_completed"]
    if value == nil
      value = 0
    end
    ap value
    db.execute("UPDATE todos
      SET completed =? WHERE id =?", [value, id])
    redirect('/todos')
  end

  post '/todos/:id/delete' do | id |
    db.execute("DELETE FROM todos WHERE id =?", id)
    redirect("/todos")
  end
end
