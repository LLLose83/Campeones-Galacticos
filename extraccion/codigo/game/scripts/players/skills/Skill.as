package players.skills
{
   import players.effects.Effect;
   import players.effects.EffectsFactory;
   import txt.TextLoader;
   
   public class Skill
   {
      
      public static const ATTACK:int = 1;
      
      public static const DEFENSE:int = 2;
      
      private var _id:String;
      
      private var _ownerID:String;
      
      private var _type:int;
      
      private var _name:String;
      
      private var _mp_cost:int;
      
      private var _power:Number;
      
      private var _skillNumber:int;
      
      private var _data:Object;
      
      private var _soundInfo:Array;
      
      public function Skill(param1:Object, param2:String)
      {
         super();
         this._data = param1;
         this._ownerID = param2;
         this.InitializeSkill();
      }
      
      private function InitializeSkill() : void
      {
         this._id = String(this._data.id);
         this._type = int(this._data.type);
         this._name = String(TextLoader.Instance.Texts[this._ownerID + this._id]);
         this._power = Number(this._data.power);
         this._mp_cost = int(this._data.mpcost);
         this._soundInfo = this._data.soundinfo as Array;
      }
      
      public function GenerateEffects() : Vector.<Effect>
      {
         var _loc2_:Object = null;
         var _loc1_:Vector.<Effect> = new Vector.<Effect>();
         if(this._type == DEFENSE)
         {
            _loc2_ = new Object();
            _loc2_.id = EffectsFactory.DAMAGE_REDUCTION;
            _loc2_.power = int(this._power);
            _loc1_.push(EffectsFactory.CreateEffect(_loc2_,Effect.SOURCE_SKILL));
         }
         if(this._data.hasOwnProperty("effects"))
         {
            for each(_loc2_ in this._data.effects)
            {
               _loc1_.push(EffectsFactory.CreateEffect(_loc2_,Effect.SOURCE_SKILL));
            }
         }
         return _loc1_;
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function get mp_cost() : int
      {
         return this._mp_cost;
      }
      
      public function get power() : Number
      {
         return this._power;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get skillNumber() : int
      {
         return this._skillNumber;
      }
      
      public function set skillNumber(param1:int) : void
      {
         this._skillNumber = param1;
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
      
      public function Destroy() : void
      {
         this._data = null;
      }
      
      public function PlaySound() : void
      {
         var _loc1_:int = 0;
         var _loc2_:String = null;
         if(this._soundInfo != null)
         {
            _loc1_ = 0;
            while(_loc1_ < this._soundInfo.length)
            {
               _loc2_ = String(this._soundInfo[_loc1_].soundid);
               if(_loc2_ != "")
               {
                  Sfx.PlaySound(_loc2_,true,Number(this._soundInfo[_loc1_].volume));
               }
               _loc1_++;
            }
         }
      }
   }
}

