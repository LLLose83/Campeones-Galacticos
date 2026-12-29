package players.items
{
   import players.effects.Effect;
   import players.effects.EffectsFactory;
   import txt.TextLoader;
   
   public class Item
   {
      
      public static const ITEM_HEAL_1:String = "Heal_1";
      
      public static const ITEM_HEAL_2:String = "Heal_2";
      
      public static const ITEM_HEAL_3:String = "Heal_3";
      
      public static const ITEM_COURAGE_1:String = "Courage_1";
      
      public static const ITEM_COURAGE_2:String = "Courage_2";
      
      public static const ITEM_COURAGE_3:String = "Courage_3";
      
      public static const ITEM_HARDNESS_1:String = "Hardness_1";
      
      public static const ITEM_HARDNESS_2:String = "Hardness_2";
      
      public static const ITEM_HARDNESS_3:String = "Hardness_3";
      
      public static const ITEM_ADRENALIN_1:String = "Adrenalin_1";
      
      public static const ITEM_ADRENALIN_2:String = "Adrenalin_2";
      
      public static const ITEM_ADRENALIN_3:String = "Adrenalin_3";
      
      public static const ITEM_RECHARGE_1:String = "Recharge_1";
      
      public static const ITEM_RECHARGE_2:String = "Recharge_2";
      
      public static const ITEM_RECHARGE_3:String = "Recharge_3";
      
      public static const ITEM_PURIFY:String = "Purify";
      
      public static const ITEM_ELIXIR:String = "Elixir";
      
      public static const ITEM_INVULNERABILITY:String = "Invulnerability";
      
      public static const ITEM_BONUS_XP:String = "Bonusxp";
      
      public static const ITEM_BONUS_GOLD:String = "Bonusgold";
      
      public static const ITEM_SWITCH:String = "Switch";
      
      public static const ITEM_SWITCH_E:String = "SwitchE";
      
      public static const ITEM_REVIVE:String = "Revive";
      
      public static const ITEM_DOUBLE_ACTION:String = "Doubleaction";
      
      private var _id:String;
      
      private var _charges:int;
      
      private var _name:String;
      
      private var _description:String;
      
      private var _targetable:Boolean;
      
      private var _data:Object;
      
      public function Item(param1:String)
      {
         super();
         this._id = param1;
         this._charges = 1;
         this.InitializeItem();
      }
      
      private function InitializeItem() : void
      {
         this.SearchData();
         this._targetable = Boolean(this._data.targeteable);
         this._name = String(TextLoader.Instance.Texts["Item_" + this._id + "_Name"]);
         this._description = "Description " + this._id;
      }
      
      private function SearchData() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:Boolean = false;
         _loc3_ = 0;
         _loc4_ = true;
         _loc2_ = JasonConfigLoader.Instance.data.items;
         while(_loc3_ < _loc2_.length && _loc4_)
         {
            _loc1_ = _loc2_[_loc3_];
            if(_loc1_.id == this._id)
            {
               this._data = _loc1_;
               _loc4_ = false;
            }
            else
            {
               _loc3_++;
            }
         }
      }
      
      public function GenerateEffects() : Vector.<Effect>
      {
         var _loc1_:Vector.<Effect> = null;
         var _loc2_:Object = null;
         if(this._data != null && this._data.hasOwnProperty("effects"))
         {
            _loc1_ = new Vector.<Effect>();
            for each(_loc2_ in this._data.effects)
            {
               _loc1_.push(EffectsFactory.CreateEffect(_loc2_,Effect.SOURCE_ITEM));
            }
         }
         return _loc1_;
      }
      
      public function get id() : String
      {
         return this._id;
      }
      
      public function get charges() : int
      {
         return this._charges;
      }
      
      public function set charges(param1:int) : void
      {
         this._charges = param1;
      }
      
      public function get targetable() : Boolean
      {
         return this._targetable;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function GetStatsAffectedByEffects() : String
      {
         var _loc1_:String = null;
         var _loc2_:String = null;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         _loc1_ = "";
         _loc4_ = 0;
         if(this._data.hasOwnProperty("effects"))
         {
            for each(_loc3_ in this._data.effects)
            {
               _loc2_ = EffectsFactory.GetStatsAfectedByEffect(String(_loc3_.id));
               if(_loc2_ != null)
               {
                  if(_loc4_ > 0)
                  {
                     _loc1_ += ",";
                  }
                  _loc1_ += _loc2_;
                  _loc4_++;
               }
            }
         }
         return _loc1_;
      }
   }
}

