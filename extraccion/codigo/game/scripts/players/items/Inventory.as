package players.items
{
   public class Inventory
   {
      
      private var _max_capacity:int;
      
      private var _current_capacity:int;
      
      private var _items:Vector.<Item>;
      
      public function Inventory()
      {
         super();
         this._items = new Vector.<Item>();
      }
      
      public function AddItem(param1:String, param2:int = 1, param3:Boolean = false) : void
      {
         var _loc4_:Item = null;
         _loc4_ = this.SearchItem(param1);
         if(_loc4_ != null)
         {
            _loc4_.charges += param2;
         }
         else
         {
            _loc4_ = new Item(param1);
            _loc4_.charges += param2 - 1;
            this._items.push(_loc4_);
         }
         if(_loc4_.charges > 99)
         {
            _loc4_.charges = 99;
         }
         if(param3)
         {
            this.CheckAchievement();
            this.UpdatePersistance();
         }
      }
      
      private function CheckAchievement() : void
      {
         if(this._items.length == (JasonConfigLoader.Instance.data.shop.inventoryorder as Array).length)
         {
            MainApp.instance.EarnBadge("buy_all_shop_items");
         }
      }
      
      public function SellItem(param1:String) : void
      {
         var _loc2_:Item = null;
         _loc2_ = this.SearchItem(param1);
         if(_loc2_ != null)
         {
            --_loc2_.charges;
         }
      }
      
      public function UseItem(param1:String) : void
      {
         var _loc2_:Item = null;
         _loc2_ = this.SearchItem(param1);
         if(_loc2_ != null)
         {
            --_loc2_.charges;
         }
      }
      
      public function SearchItem(param1:String) : Item
      {
         var _loc2_:Boolean = false;
         var _loc3_:int = 0;
         var _loc4_:Item = null;
         _loc4_ = null;
         _loc2_ = true;
         _loc3_ = 0;
         while(_loc2_ && _loc3_ < this._items.length)
         {
            if(this._items[_loc3_].id == param1)
            {
               _loc4_ = this._items[_loc3_];
               _loc2_ = false;
            }
            else
            {
               _loc3_++;
            }
         }
         return _loc4_;
      }
      
      public function get items() : Vector.<Item>
      {
         return this._items;
      }
      
      public function UpdatePersistance() : void
      {
         var _loc1_:Array = null;
         var _loc2_:Item = null;
         _loc1_ = new Array();
         for each(_loc2_ in this._items)
         {
            _loc1_.push({
               "id":_loc2_.id,
               "amount":_loc2_.charges
            });
         }
         Persistence.setValue("inventory",_loc1_);
      }
      
      public function GetItemAmount(param1:String) : int
      {
         var _loc2_:Item = null;
         _loc2_ = this.SearchItem(param1);
         if(_loc2_ != null)
         {
            return _loc2_.charges;
         }
         return 0;
      }
   }
}

